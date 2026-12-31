
package com.skillbridge.web;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.MultiFormatWriter;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;

import com.lowagie.text.Document;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Image;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Rectangle;
import com.lowagie.text.pdf.PdfContentByte;
import com.lowagie.text.pdf.PdfPageEventHelper;
import com.lowagie.text.pdf.PdfWriter;

import com.skillbridge.util.Db;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/app/certificates/*")
public class CertificateServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId = ((Number) session.getAttribute("userId")).intValue();

        String path = request.getPathInfo();

        if ("/download".equals(path)) {
            downloadCertificate(request, response, userId);
            return;
        }

        try (Connection con = Db.get()) {

            // Completed sessions eligible for certificates.
            // Both actual participants must have confirmed completion.
            String eligibleSql =
                "SELECT s.id AS session_id, sk.skill_name, " +
                "s.completed_at::date AS completion_date " +
                "FROM sessions s " +
                "JOIN skill_requests r ON r.id = s.request_id " +
                "JOIN skills sk ON sk.id = r.skill_id " +
                "WHERE s.status = 'completed' " +
                "AND (r.requester_id = ? OR r.receiver_id = ?) " +
                "AND EXISTS (" +
                " SELECT 1 FROM session_completions sc " +
                " WHERE sc.session_id = s.id " +
                " AND sc.user_id = r.requester_id" +
                ") " +
                "AND EXISTS (" +
                " SELECT 1 FROM session_completions sc " +
                " WHERE sc.session_id = s.id " +
                " AND sc.user_id = r.receiver_id" +
                ") " +
                "AND NOT EXISTS (" +
                " SELECT 1 FROM certificates c " +
                " WHERE c.user_id = ? AND c.session_id = s.id" +
                ") " +
                "ORDER BY s.completed_at DESC";

            List<Map<String, Object>> eligible = new ArrayList<>();

            try (PreparedStatement ps = con.prepareStatement(eligibleSql)) {

                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.setInt(3, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();

                        item.put("sessionId", rs.getInt("session_id"));
                        item.put("skillName", rs.getString("skill_name"));
                        item.put("completionDate",
                                 rs.getDate("completion_date"));

                        eligible.add(item);
                    }
                }
            }

            request.setAttribute("eligibleSessions", eligible);

            // Already issued certificates.
            String issuedSql =
                "SELECT id, certificate_code, skill_name, " +
                "completion_date, issued_at, session_id " +
                "FROM certificates " +
                "WHERE user_id = ? " +
                "ORDER BY issued_at DESC";

            List<Map<String, Object>> issued = new ArrayList<>();

            try (PreparedStatement ps = con.prepareStatement(issuedSql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();

                        item.put("id", rs.getInt("id"));
                        item.put("code", rs.getString("certificate_code"));
                        item.put("skill", rs.getString("skill_name"));
                        item.put("completionDate",
                                 rs.getDate("completion_date"));
                        item.put("issuedAt", rs.getTimestamp("issued_at"));
                        item.put("sessionId", rs.getInt("session_id"));

                        issued.add(item);
                    }
                }
            }

            request.setAttribute("issuedCertificates", issued);

            request.getRequestDispatcher(
                "/WEB-INF/views/certificates.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            throw new ServletException(
                "Unable to load certificates.", e
            );
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId = ((Number) session.getAttribute("userId")).intValue();

        if (!"issue".equals(request.getParameter("action"))) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        int sessionId;

        try {
            sessionId = Integer.parseInt(
                request.getParameter("sessionId")
            );

            if (sessionId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid session ID."
            );
            return;
        }

        try (Connection con = Db.get()) {

            con.setAutoCommit(false);

            try {
                /*
                 * Lock the session row to prevent simultaneous
                 * certificate issuance for the same session.
                 */
                String checkSql =
                    "SELECT sk.skill_name, s.completed_at::date " +
                    "FROM sessions s " +
                    "JOIN skill_requests r ON r.id = s.request_id " +
                    "JOIN skills sk ON sk.id = r.skill_id " +
                    "WHERE s.id = ? " +
                    "AND s.status = 'completed' " +
                    "AND (r.requester_id = ? OR r.receiver_id = ?) " +
                    "AND EXISTS (" +
                    " SELECT 1 FROM session_completions sc " +
                    " WHERE sc.session_id = s.id " +
                    " AND sc.user_id = r.requester_id" +
                    ") " +
                    "AND EXISTS (" +
                    " SELECT 1 FROM session_completions sc " +
                    " WHERE sc.session_id = s.id " +
                    " AND sc.user_id = r.receiver_id" +
                    ") " +
                    "FOR UPDATE OF s";

                String skillName;
                java.sql.Date completionDate;

                try (PreparedStatement ps =
                         con.prepareStatement(checkSql)) {

                    ps.setInt(1, sessionId);
                    ps.setInt(2, userId);
                    ps.setInt(3, userId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new IllegalArgumentException(
                                "Session is not eligible for a certificate."
                            );
                        }

                        skillName = rs.getString("skill_name");
                        completionDate = rs.getDate("completed_at");
                    }
                }

                // Prevent duplicate certificate for the same user/session.
                String duplicateSql =
                    "SELECT id FROM certificates " +
                    "WHERE user_id = ? AND session_id = ?";

                try (PreparedStatement ps =
                         con.prepareStatement(duplicateSql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, sessionId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {
                            con.rollback();

                            response.sendRedirect(
                                request.getContextPath()
                                + "/app/certificates?alreadyIssued=1"
                            );
                            return;
                        }
                    }
                }

                String certificateCode =
                    "SB-" + UUID.randomUUID()
                                .toString()
                                .replace("-", "")
                                .substring(0, 12)
                                .toUpperCase();

                UUID verificationToken = UUID.randomUUID();

                String insertSql =
                    "INSERT INTO certificates " +
                    "(user_id, certificate_code, skill_name, " +
                    "completion_date, verification_token, session_id) " +
                    "VALUES (?, ?, ?, ?, ?, ?)";

                try (PreparedStatement ps =
                         con.prepareStatement(insertSql)) {

                    ps.setInt(1, userId);
                    ps.setString(2, certificateCode);
                    ps.setString(3, skillName);
                    ps.setDate(4, completionDate);
                    ps.setObject(5, verificationToken);
                    ps.setInt(6, sessionId);

                    ps.executeUpdate();
                }

                con.commit();

            } catch (IllegalArgumentException e) {

                con.rollback();

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    e.getMessage()
                );
                return;

            } catch (Exception e) {

                con.rollback();
                throw e;

            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            throw new ServletException(
                "Certificate issuance failed.", e
            );
        }

        response.sendRedirect(
            request.getContextPath() + "/app/certificates?issued=1"
        );
    }

    private void downloadCertificate(HttpServletRequest request,
                                     HttpServletResponse response,
                                     int userId)
            throws IOException, ServletException {

        int certificateId;

        try {
            certificateId = Integer.parseInt(
                request.getParameter("id")
            );

            if (certificateId <= 0) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String sql =
            "SELECT c.certificate_code, c.skill_name, " +
            "c.completion_date, c.issued_at, c.verification_token, " +
            "u.full_name " +
            "FROM certificates c " +
            "JOIN users u ON u.id = c.user_id " +
            "WHERE c.id = ? AND c.user_id = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, certificateId);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {

                if (!rs.next()) {
                    response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                    );
                    return;
                }

                String code = rs.getString("certificate_code");
                String skill = rs.getString("skill_name");
                String learner = rs.getString("full_name");
                String token = rs.getString("verification_token");

                java.sql.Date completion =
                    rs.getDate("completion_date");

                Timestamp issued = rs.getTimestamp("issued_at");

                createPdf(
                    response, request, code, skill, learner,
                    token, completion, issued
                );
            }

        } catch (Exception e) {
            throw new ServletException(
                "PDF generation failed.", e
            );
        }
    }

    private void createPdf(HttpServletResponse response,
                           HttpServletRequest request,
                           String code,
                           String skill,
                           String learner,
                           String token,
                           java.sql.Date completion,
                           Timestamp issued)
            throws Exception {

        response.setContentType("application/pdf");

        response.setHeader(
            "Content-Disposition",
            "attachment; filename=SkillBridge-" + code + ".pdf"
        );

        Document document = new Document(
            PageSize.A4.rotate(), 48, 48, 38, 38
        );

        PdfWriter writer = PdfWriter.getInstance(
            document, response.getOutputStream()
        );

        writer.setPageEvent(new PdfPageEventHelper() {

            @Override
            public void onEndPage(PdfWriter writer, Document doc) {

                PdfContentByte canvas = writer.getDirectContent();
                Rectangle page = doc.getPageSize();

                canvas.setColorStroke(new Color(190, 150, 65));
                canvas.setLineWidth(3);

                canvas.rectangle(
                    22, 22,
                    page.getWidth() - 44,
                    page.getHeight() - 44
                );

                canvas.stroke();

                canvas.setColorStroke(new Color(225, 205, 155));
                canvas.setLineWidth(1);

                canvas.rectangle(
                    30, 30,
                    page.getWidth() - 60,
                    page.getHeight() - 60
                );

                canvas.stroke();
            }
        });

        document.open();

        // Official SkillBridge logo.
        String logoPath = getServletContext().getRealPath(
            "/assets/logo.png"
        );

        if (logoPath != null && new File(logoPath).exists()) {

            Image logo = Image.getInstance(logoPath);
            logo.scaleToFit(145, 65);
            logo.setAlignment(Element.ALIGN_CENTER);

            document.add(logo);
        }

        Font heading = FontFactory.getFont(
            FontFactory.HELVETICA_BOLD,
            30,
            new Color(35, 50, 85)
        );

        Font subtitle = FontFactory.getFont(
            FontFactory.HELVETICA,
            13,
            new Color(105, 105, 105)
        );

        Font nameFont = FontFactory.getFont(
            FontFactory.HELVETICA_BOLD,
            27,
            new Color(30, 55, 95)
        );

        Font body = FontFactory.getFont(
            FontFactory.HELVETICA,
            14,
            Color.DARK_GRAY
        );

        Font skillFont = FontFactory.getFont(
            FontFactory.HELVETICA_BOLD,
            21,
            new Color(160, 115, 35)
        );

        Paragraph title = new Paragraph(
            "CERTIFICATE OF COMPLETION", heading
        );

        title.setAlignment(Element.ALIGN_CENTER);
        title.setSpacingBefore(8);
        title.setSpacingAfter(12);

        document.add(title);

        Paragraph tagline = new Paragraph(
            "Connect Skills. Exchange Knowledge. Grow Together.",
            subtitle
        );

        tagline.setAlignment(Element.ALIGN_CENTER);
        tagline.setSpacingAfter(24);

        document.add(tagline);

        Paragraph intro = new Paragraph(
            "This certificate is proudly presented to",
            body
        );

        intro.setAlignment(Element.ALIGN_CENTER);
        intro.setSpacingAfter(14);

        document.add(intro);

        Paragraph learnerName = new Paragraph(learner, nameFont);

        learnerName.setAlignment(Element.ALIGN_CENTER);
        learnerName.setSpacingAfter(15);

        document.add(learnerName);

        Paragraph completed = new Paragraph(
            "for successfully completing the learning session in",
            body
        );

        completed.setAlignment(Element.ALIGN_CENTER);
        completed.setSpacingAfter(12);

        document.add(completed);

        Paragraph skillName = new Paragraph(skill, skillFont);

        skillName.setAlignment(Element.ALIGN_CENTER);
        skillName.setSpacingAfter(20);

        document.add(skillName);

        String completionText = completion == null
            ? "Completion date unavailable"
            : completion.toLocalDate().toString();

        Paragraph date = new Paragraph(
            "Completion Date: " + completionText,
            body
        );

        date.setAlignment(Element.ALIGN_CENTER);
        date.setSpacingAfter(7);

        document.add(date);

        String issuedText = issued == null
            ? "Issue date unavailable"
            : issued.toLocalDateTime().toLocalDate().toString();

        Paragraph issueDate = new Paragraph(
            "Issue Date: " + issuedText,
            subtitle
        );

        issueDate.setAlignment(Element.ALIGN_CENTER);
        issueDate.setSpacingAfter(7);

        document.add(issueDate);

        Paragraph certificateNumber = new Paragraph(
            "Certificate ID: " + code,
            subtitle
        );

        certificateNumber.setAlignment(Element.ALIGN_CENTER);
        certificateNumber.setSpacingAfter(12);

        document.add(certificateNumber);

        String verifyUrl =
            request.getScheme() + "://"
            + request.getServerName()
            + (request.getServerPort() == 80
                || request.getServerPort() == 443
                ? "" : ":" + request.getServerPort())
            + request.getContextPath()
            + "/verify-certificate?token=" + token;

        BitMatrix matrix = new MultiFormatWriter().encode(
            verifyUrl,
            BarcodeFormat.QR_CODE,
            150,
            150
        );

        ByteArrayOutputStream qrOutput =
            new ByteArrayOutputStream();

        MatrixToImageWriter.writeToStream(
            matrix, "PNG", qrOutput
        );

        Image qr = Image.getInstance(qrOutput.toByteArray());

        qr.scaleToFit(78, 78);
        qr.setAlignment(Element.ALIGN_CENTER);

        document.add(qr);

        Paragraph verification = new Paragraph(
            "Scan QR code to verify this certificate",
            subtitle
        );

        verification.setAlignment(Element.ALIGN_CENTER);
        verification.setSpacingBefore(4);

        document.add(verification);

        document.close();
    }
}
