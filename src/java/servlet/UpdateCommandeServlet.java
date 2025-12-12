// src/main/java/servlet/UpdateCommandeServlet.java

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import dao.CommandeDAO; // Assurez-vous d'avoir une méthode de mise à jour ici

import java.io.IOException;

@WebServlet("/UpdateCommandeServlet")
public class UpdateCommandeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CommandeDAO commandeDAO = new CommandeDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        // 1. Récupérer les paramètres du formulaire
        String idCommandeStr = request.getParameter("idCommande");
        String nouveauStatut = request.getParameter("nouveauStatut"); // Devrait être "Validée" ici
        
        int idCommande = -1;

        try {
            idCommande = Integer.parseInt(idCommandeStr);
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("erreur", "ID de commande invalide.");
           response.sendRedirect("ADM.jsp?section=commandes");
            return;
        }

        // 2. Mettre à jour le statut dans la base de données
        boolean success = commandeDAO.updateStatutCommande(idCommande, nouveauStatut);

        // 3. Redirection et messages
        if (success) {
            request.getSession().setAttribute("message", "Le statut de la commande " + idCommande + " a été mis à jour à '" + nouveauStatut + "'.");
        } else {
            request.getSession().setAttribute("erreur", "Échec de la mise à jour du statut de la commande " + idCommande + ".");
        }

        // Retourner à la page affichant la liste des commandes
        response.sendRedirect("ADM.jsp?section=commandes"); 
    }
}