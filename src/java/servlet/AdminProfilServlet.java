package servlet;

import dao.AdministrateurDAO;
import model.Administrateur;
import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/AdminProfilServlet")
public class AdminProfilServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private AdministrateurDAO adminDAO = new AdministrateurDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Administrateur admin = (Administrateur) session.getAttribute("user");

        // 1. Vérification de l'authentification et du rôle
        if (admin == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("connexion.jsp");
            return;
        }

        // Simule la gestion de la section "mesInfosSection"
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "mesInfos"; // Action par défaut pour l'affichage du profil admin
        }
        
        // La JSP (ADM.jsp) doit afficher la section correspondante
        request.setAttribute("sectionActive", action + "Section");

        // Rendre l'objet Admin disponible pour la JSP (si l'objet de session n'est pas suffisant)
        request.setAttribute("adminInfos", admin);
        
        // 2. Renvoi à la page unique du tableau de bord Admin
        request.getRequestDispatcher("ADM.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Administrateur admin = (Administrateur) session.getAttribute("user");
        
        if (admin == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("connexion.jsp");
            return;
        }

        // Maintient la section affichée
        request.setAttribute("sectionActive", "mesInfosSection"); 

        String email = request.getParameter("email");
        String ancienMotDePasse = request.getParameter("ancienMotDePasse");
        String nouveauMotDePasse = request.getParameter("nouveauMotDePasse");
        String confirmation = request.getParameter("confirmation");

        // Modification email
        admin.setEmail(email);

        // Gestion du changement de mot de passe
        if (ancienMotDePasse != null && !ancienMotDePasse.isEmpty()) {
            
            if (!BCrypt.checkpw(ancienMotDePasse, admin.getMotDePasse())) {
                request.setAttribute("error", "L'ancien mot de passe est incorrect.");
                request.getRequestDispatcher("ADM.jsp").forward(request, response);
                return;
            }

            if (nouveauMotDePasse == null || nouveauMotDePasse.isEmpty() || !nouveauMotDePasse.equals(confirmation)) {
                request.setAttribute("error", "Le nouveau mot de passe et la confirmation ne correspondent pas.");
                request.getRequestDispatcher("ADM.jsp").forward(request, response);
                return;
            }

            String hashed = BCrypt.hashpw(nouveauMotDePasse, BCrypt.gensalt());
            admin.setMotDePasse(hashed);
        }

        // Mise à jour en base
        boolean updated = adminDAO.update(admin); // Assurez-vous d'avoir une méthode 'update' dans AdministrateurDAO

        if (updated) {
            session.setAttribute("user", admin); 
            request.setAttribute("success", "Profil Administrateur mis à jour avec succès !");
        } else {
            request.setAttribute("error", "Erreur lors de la mise à jour du profil Administrateur.");
        }
        
        // Retourne à ADM.jsp pour afficher le statut
        request.getRequestDispatcher("ADM.jsp").forward(request, response);
    }
}