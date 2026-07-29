package com.hospital.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Properties;
import java.io.File;

import jakarta.activation.DataHandler;
import jakarta.activation.FileDataSource;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeMultipart;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/OutlookMailTest")
public class OutlookMailTest extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String EMAIL = "mareeswaran.r@devopstrioglobal.com";
    private static final String APP_PASSWORD = "wrblpmcvvcscwwdf";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            // SMTP Settings
            Properties props = new Properties();
            props.put("mail.smtp.host", "smtp.office365.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.ssl.protocols", "TLSv1.2");

            Session mailSession = Session.getInstance(props, new jakarta.mail.Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL, APP_PASSWORD);
                }
            });

            MimeMessage message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(EMAIL, "CareSuite"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse("mareeswaran.r@devopstrioglobal.com"));
            message.setSubject("CareSuite - Password Reset Request");

            // MULTIPART CONTAINER
            MimeMultipart multipart = new MimeMultipart("related");

            // 1. HTML BODY
            MimeBodyPart htmlPart = new MimeBodyPart();
            htmlPart.setContent(getCaresuiteDesign(), "text/html; charset=UTF-8");
            multipart.addBodyPart(htmlPart);

            // 2. ATTACH BANNER IMAGE (cid:bannerImage)
            String bannerPath = getServletContext().getRealPath("/uploads/banner1234.png");
            attachImage(multipart, bannerPath, "bannerImage");

            // 3. ATTACH LOGO IMAGE (cid:logoImage)
            String logoPath = getServletContext().getRealPath("/uploads/d1.png");
            attachImage(multipart, logoPath, "logoImage");

            message.setContent(multipart);
            Transport.send(message);

            out.println("<body style='font-family:sans-serif; text-align:center; padding-top:100px;'>");
            out.println("<div style='background:white; display:inline-block; padding:50px; border-radius:20px; box-shadow:0 10px 30px rgba(0,0,0,0.1);'>");
            out.println("<h1 style='color:#339966;'>✔ Email Sent Successfully!</h1>");
            out.println("<p>The overlapping frame design has been delivered to your inbox.</p>");
            out.println("</div></body>");

        } catch (Exception e) {
            out.println("<body style='padding:20px;'><h2 style='color:red;'>Error:</h2><pre>");
            e.printStackTrace(out);
            out.println("</pre></body>");
        }
    }

    private void attachImage(MimeMultipart multipart, String path, String cid) throws Exception {
        File file = new File(path);
        if (file.exists()) {
            MimeBodyPart imagePart = new MimeBodyPart();
            imagePart.setDataHandler(new DataHandler(new FileDataSource(file)));
            imagePart.setHeader("Content-ID", "<" + cid + ">");
            imagePart.setDisposition(MimeBodyPart.INLINE);
            multipart.addBodyPart(imagePart);
        }
    }

    private String getCaresuiteDesign() {
        String today = new SimpleDateFormat("dd MMM, yyyy").format(new Date());

        return "<!DOCTYPE html>" +
            "<html>" +
            "<head>" +
            "  <meta charset='UTF-8'>" +
            "  <meta name='viewport' content='width=device-width, initial-scale=1.0'>" +
            "</head>" +
            "<body style='margin:0;padding:0;background:#eeeeee;font-family:Arial,sans-serif;'>" +

            "<table width='100%' cellpadding='0' cellspacing='0' border='0' style='background:#eeeeee;'>" +
            "  <tr>" +
            "    <td align='center'>" +

            "      <table width='830' cellpadding='0' cellspacing='0' border='0' style='width:830px;background:#eeeeee;'>" +
            "        <tr>" +
            "          <td align='center' style='padding:0 25px 40px 25px;'>" +

            "            <table width='700' cellpadding='0' cellspacing='0' border='0' style='width:700px;background:#ffffff;border-radius:38px;overflow:hidden;margin-top:40px;box-shadow:0 12px 35px rgba(0,0,0,0.18);'>" +

            "              <!-- HEADER -->" +
            "              <tr>" +
            "                <td style='background:#339966;padding:55px 30px 50px 30px;text-align:center;'>" +
            "                  <div style='font-size:46px;font-weight:bold;color:#ffffff;line-height:1.2;'>Password Reset Request</div>" +
            "                  <div style='font-size:20px;color:#d8f0df;margin-top:12px;'>Secure access to your platform account</div>" +
            "                </td>" +
            "              </tr>" +

            "              <!-- BODY -->" +
            "              <tr>" +
            "                <td style='padding:45px 55px 50px 55px;background:#ffffff;'>" +

            "                  <div style='text-align:right;font-size:18px;color:#222;margin-bottom:30px;'>" + today + "</div>" +

            "                  <div style='font-size:28px;color:#333;margin-bottom:22px;'>Hello applineic,</div>" +

            "                  <div style='font-size:18px;color:#555;line-height:30px;margin-bottom:35px;'>" +
            "                    You requested to reset your password. Use the OTP below:" +
            "                  </div>" +

            "                  <!-- OTP BOX -->" +
            "                  <table align='center' cellpadding='0' cellspacing='0' border='0' style='width:430px;background:#ececec;border-radius:22px;margin:0 auto 45px auto;'>" +
            "                    <tr>" +
            "                      <td align='center' style='padding:24px 20px;'>" +
            "                        <div style='font-size:16px;font-weight:bold;color:#333;margin-bottom:15px;'>Your Verification Code</div>" +
            "                        <div style='font-size:50px;font-weight:bold;color:#222;letter-spacing:12px;'>9 6 2 8 0 1</div>" +
            "                      </td>" +
            "                    </tr>" +
            "                  </table>" +

            "                  <!-- NOTE -->" +
            "                  <table width='100%' cellpadding='0' cellspacing='0' border='0' style='margin-bottom:45px;'>" +
            "                    <tr>" +
            "                      <td width='5' style='background:#2faa60;border-radius:4px;'></td>" +
            "                      <td style='padding-left:18px;font-size:16px;color:#555;line-height:30px;'>" +
            "                        Enter this code in the verification page to complete your process. " +
            "                        If you didn't request this verification, please ignore this email or contact our support team immediately." +
            "                      </td>" +
            "                    </tr>" +
            "                  </table>" +

            "                  <!-- HELP -->" +
            "                  <div style='text-align:center;font-size:16px;color:#555;line-height:32px;margin-bottom:45px;'>" +
            "                    Need help? Ask at " +
            "                    <a href='mailto:product@devopstrioglobal.com' style='color:#222;font-weight:bold;text-decoration:none;'>product@devopstrioglobal.com</a>" +
            "                    <br>or<br>" +
            "                    visit our <a href='#' style='color:#222;font-weight:bold;text-decoration:none;'>Help Center</a>" +
            "                  </div>" +

            "                  <hr style='border:none;border-top:1px dashed #cccccc;margin:0 0 25px 0;'>" +

            "                  <div style='text-align:center;font-size:15px;color:#666;'>" +
            "                    Explore more of our products and modernize your workflow. " +
            "                    <a href='#' style='color:#4a63ff;text-decoration:none;'>Click here</a>" +
            "                  </div>" +

            "                </td>" +
            "              </tr>" +

            "              <!-- FOOTER -->" +
            "              <tr>" +
            "                <td align='center' valign='top' style='padding:0;margin:0;'>" +

            "                  <!--[if mso]>" +
            "                  <v:rect xmlns:v='urn:schemas-microsoft-com:vml' fill='true' stroke='false' " +
            "                    style='width:700px;height:280px;'>" +
            "                    <v:fill color='#962964' />" +
            "                    <v:textbox inset='0,0,0,0'>" +
            "                  <![endif]-->" +

            "                  <table width='100%' cellpadding='0' cellspacing='0' border='0' " +
            "                    style=\"background:#962964;" +
            "                    background-image:linear-gradient(90deg,#522c72,#962964,#ce2453,#dd5c54,#e79e57);" +
            "                    color:#ffffff;\">" +

            "                    <tr>" +
            "                      <td style='padding:45px 40px 25px 40px;color:#ffffff;'>" +

            "                        <table width='100%' cellpadding='0' cellspacing='0' border='0'>" +
            "                          <tr valign='top'>" +

            "                            <td width='33%' style='padding-right:20px;vertical-align:top;'>" +
            "                              <div style='font-size:26px;font-weight:bold;margin-bottom:18px;color:#ffffff;line-height:32px;'>" +
            "                                Devopstrio" +
            "                              </div>" +
            "                              <div style='font-size:13px;line-height:22px;color:#ffffff;'>" +
            "                                Transforming businesses through innovative DevOps solutions. " +
            "                                We help organizations achieve faster delivery, improved reliability, and scalable infrastructure." +
            "                              </div>" +
            "                            </td>" +

            "                            <td width='33%' style='padding-right:20px;vertical-align:top;'>" +
            "                              <div style='font-size:20px;font-weight:bold;margin-bottom:18px;color:#ffffff;line-height:28px;'>" +
            "                                Contact Info" +
            "                              </div>" +
            "                              <div style='font-size:13px;line-height:24px;color:#ffffff;'>" +
            "                                128, City Road, London, EC1V 2NX<br>" +
            "                                United Kingdom<br><br>" +
            "                                +44 7471 482903<br>" +
            "                                info@devopstrioglobal.com" +
            "                              </div>" +
            "                            </td>" +

            "                            <td width='33%' style='vertical-align:top;'>" +
            "                              <div style='font-size:20px;font-weight:bold;margin-bottom:18px;color:#ffffff;line-height:28px;'>" +
            "                                Disclaimer" +
            "                              </div>" +
            "                              <div style='font-size:13px;line-height:25px;color:#ffffff;'>" +
            "                                Privacy Policy<br>" +
            "                                Terms of Service<br>" +
            "                                Cookie Policy<br>" +
            "                                Help Center<br>" +
            "                                Compliance" +
            "                              </div>" +
            "                            </td>" +

            "                          </tr>" +
            "                        </table>" +

            "                        <table width='100%' cellpadding='0' cellspacing='0' border='0' style='margin-top:30px;'>" +
            "                          <tr>" +
            "                            <td style='border-top:1px solid #b76a95;padding-top:15px;text-align:center;font-size:11px;color:#ffffff;'>" +
            "                              © 2026 Devopstrio. All rights reserved." +
            "                            </td>" +
            "                          </tr>" +
            "                        </table>" +

            "                      </td>" +
            "                    </tr>" +
            "                  </table>" +

            "                  <!--[if mso]>" +
            "                    </v:textbox>" +
            "                  </v:rect>" +
            "                  <![endif]-->" +

            "                </td>" +
            "              </tr>" +

            "            </table>" +
            "          </td>" +
            "        </tr>" +
            "      </table>" +

            "    </td>" +
            "  </tr>" +
            "</table>" +

            "</body>" +
            "</html>";
    }}