package servlet;

import dao.AdministrateurDAO;
import model.Administrateur;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/adminInscription")
public class AdminInscriptionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private AdministrateurDAO adminDAO = new AdministrateurDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Récupération et trim
        String nom = safe(request.getParameter("nom"));
        String email = safe(request.getParameter("email"));
        String motDePasse = safe(request.getParameter("motDePasse"));
        String confirmation = safe(request.getParameter("confirmation"));

        // Validations basiques
        if (nom.isEmpty() || email.isEmpty() || motDePasse.isEmpty() || confirmation.isEmpty()) {
            request.setAttribute("error", "Tous les champs sont requis.");
            request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
            return;
        }

        if (!motDePasse.equals(confirmation)) {
            request.setAttribute("error", "Les mots de passe ne correspondent pas.");
            request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
            return;
        }

        // Vérifier si l'email existe déjà
        if (adminDAO.getByEmail(email) != null) {
            request.setAttribute("error", "Un administrateur existe déjà avec cet email.");
            request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
            return;
        }

        // Hachage du mot de passe
        String hash = BCrypt.hashpw(motDePasse, BCrypt.gensalt());

        // Création de l'objet administrateur
        Administrateur admin = new Administrateur();
        admin.setNom(nom);
        admin.setEmail(email);
        admin.setMotDePasse(hash);

        boolean created = adminDAO.insert(admin);

        if (created) {
            request.setAttribute("success", "Administrateur créé avec succès.");
            request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "Erreur lors de la création. Vérifiez les logs et réessayez.");
            request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
        }
    }

    // Méthode utilitaire pour éviter NPE et trim
    private String safe(String s) {
        return s == null ? "" : s.trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Affiche le formulaire si on accède en GET
        request.getRequestDispatcher("admin_inscription.jsp").forward(request, response);
    }
}
