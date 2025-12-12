package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/deconnexion")
public class DeconnexionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

  
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        // 1. Récupérer la session existante (sans en créer une nouvelle)
        HttpSession session = request.getSession(false); 

        if (session != null) {
            // 2. ÉTAPE CRUCIALE : Destruction de la session HTTP
            // C'est ce qui supprime l'attribut "user" et le "panier" du serveur.
            session.invalidate(); 
            
            System.out.println("Déconnexion réussie : Session utilisateur invalidée.");
        } else {
             System.out.println("Déconnexion tentée, mais aucune session active trouvée.");
        }

        // 3. Redirection vers la page d'accueil après la déconnexion
        response.sendRedirect("clientdashboard.jsp"); 
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}