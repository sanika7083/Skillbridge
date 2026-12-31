
package com.skillbridge.web;

import com.skillbridge.util.Db;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/verify-certificate")
public class CertificateVerifyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String token = request.getParameter("token");

        if (token == null || token.isBlank()) {
            request.setAttribute("valid", false);
            request.getRequestDispatcher(
                "/WEB-INF/views/verify-certificate.jsp"
            ).forward(request, response);
            return;
        }

        String sql =
            "SELECT c.certificate_code, c.skill_name, " +
            "c.completion_date, c.issued_at, u.full_name " +
            "FROM certificates c " +
            "JOIN users u ON u.id = c.user_id " +
            "WHERE c.verification_token = ?";

        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setObject(1, java.util.UUID.fromString(token));

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    Map<String, Object> certificate = new HashMap<>();

                    certificate.put(
                        "code", rs.getString("certificate_code")
                    );
                    certificate.put(
                        "skill", rs.getString("skill_name")
                    );
                    certificate.put(
                        "learner", rs.getString("full_name")
                    );
                    certificate.put(
                        "completionDate", rs.getDate("completion_date")
                    );
                    certificate.put(
                        "issuedAt", rs.getTimestamp("issued_at")
                    );

                    request.setAttribute("valid", true);
                    request.setAttribute("certificate", certificate);

                } else {
                    request.setAttribute("valid", false);
                }
            }

        } catch (IllegalArgumentException e) {
            request.setAttribute("valid", false);
        } catch (Exception e) {
            throw new ServletException(
                "Certificate verification failed.", e
            );
        }

        request.getRequestDispatcher(
            "/WEB-INF/views/verify-certificate.jsp"
        ).forward(request, response);
    }
}
