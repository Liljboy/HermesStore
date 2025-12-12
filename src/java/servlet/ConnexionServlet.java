package servlet;

import dao.AdministrateurDAO;
import dao.ClientDAO;
import model.Administrateur;
import model.Client;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/Connexion")
public class ConnexionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private AdministrateurDAO adminDAO = new AdministrateurDAO();
    private ClientDAO clientDAO = new ClientDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String motDePasse = request.getParameter("motDePasse");
        String role = request.getParameter("role");

        HttpSession session = request.getSession();

        if ("admin".equalsIgnoreCase(role)) {
            // Vérifie admin
            Administrateur admin = adminDAO.getByEmail(email);

            if (admin != null && BCrypt.checkpw(motDePasse, admin.getMotDePasse())) {
                session.setAttribute("user", admin);
                session.setAttribute("role", "admin");
                response.sendRedirect("ADM.jsp"); // redirection admin
            } else {
                request.setAttribute("error", "Email ou mot de passe incorrect !");
                request.getRequestDispatcher("connexion.jsp").forward(request, response);
            }

        } else {
            // Vérifie client
            Client client = clientDAO.getByEmail(email);

            if (client != null && BCrypt.checkpw(motDePasse, client.getMotDePasse())) {
                session.setAttribute("user", client);
                session.setAttribute("role", "client");
                response.sendRedirect("clientdashboard.jsp"); // redirection client
            } else {
                request.setAttribute("error", "Email ou mot de passe incorrect !");
                request.getRequestDispatcher("connexion.jsp").forward(request, response);
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("connexion.jsp");
    }
}
