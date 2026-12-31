
package com.skillbridge.service;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

public class EmailService {

    public void sendOtp(String recipient, String otp)
            throws MessagingException {

        String username = System.getenv("SKILLBRIDGE_MAIL_USERNAME");
        String password = System.getenv("SKILLBRIDGE_MAIL_PASSWORD");

        if (username == null || password == null ||
                username.isBlank() || password.isBlank()) {
            throw new MessagingException(
                "Email service configuration is missing."
            );
        }

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.connectiontimeout", "10000");
        props.put("mail.smtp.timeout", "10000");
        props.put("mail.smtp.writetimeout", "10000");

        Session mailSession = Session.getInstance(
            props,
            new Authenticator() {
                @Override
                protected PasswordAuthentication
                getPasswordAuthentication() {
                    return new PasswordAuthentication(
                        username, password
                    );
                }
            }
        );

        Message message = new MimeMessage(mailSession);

        message.setFrom(new InternetAddress(username));

        message.setRecipients(
            Message.RecipientType.TO,
            InternetAddress.parse(recipient)
        );

       message.setSubject(
    "SkillBridge - Password Reset OTP"
);

        String html =
            "<div style='font-family:Arial,sans-serif;padding:25px;" +
            "background:#f5f7fb;border-radius:14px'>" +
            "<h2 style='color:#087e78'>SkillBridge</h2>" +
            "<h3>Password Reset Verification</h3>" +
            "<p>Your verification code is:</p>" +
            "<h1 style='letter-spacing:8px;color:#087e78'>" +
            otp + "</h1>" +
            "<p>This OTP expires in 5 minutes.</p>" +
            "<p>If you did not request this, ignore this email.</p>" +
            "<p>Connect Skills. Exchange Knowledge. Grow Together.</p>" +
            "</div>";

        message.setContent(html, "text/html; charset=UTF-8");

        Transport.send(message);
    }
}
