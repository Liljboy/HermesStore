package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import model.Client;
import model.Commande;
import model.LigneCommande;
import dao.ClientDAO;
import dao.CommandeDAO; // Assurez-vous d'avoir ce DAO
import dao.LigneCommandeDAO; // Assurez-vous d'avoir ce DAO
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

// Le servlet centralisé pour le tableau de bord client
@WebServlet("/ProfilServlet")
public class ProfilServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private ClientDAO clientDAO = new ClientDAO();
    private CommandeDAO commandeDAO = new CommandeDAO(); 
    private LigneCommandeDAO ligneCommandeDAO = new LigneCommandeDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Client client = (Client) session.getAttribute("user");

        if (client == null) {
            response.sendRedirect("connexion.jsp");
            return;
        }

        // 1. Détermination de la section (profil, commandes, déconnexion)
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "profil"; // Action par défaut
        }
        
        request.setAttribute("sectionActive", action); 

        // 2. Gestion des actions spécifiques
        switch (action) {
            case "commandes":
                try {
                    // Récupération des données pour l'historique de commandes
                    List<Commande> commandes = commandeDAO.getCommandesByClientId(client.getIdClient());
                    Map<Integer, List<LigneCommande>> lignesParCommande = new HashMap<>();

                    for (Commande cmd : commandes) {
                        List<LigneCommande> lignes = ligneCommandeDAO.getLignesCommandeByCommandeId(cmd.getIdCommande());
                        lignesParCommande.put(cmd.getIdCommande(), lignes);
                    }

                    request.setAttribute("commandesClient", commandes);
                    request.setAttribute("lignesParCommande", lignesParCommande);

                } catch (Exception e) {
                    e.printStackTrace();
                    request.setAttribute("erreur", "Erreur lors du chargement de l'historique des commandes.");
                }
                break;
                
           

            case "profil":
            default:
                // Aucune logique spéciale requise pour l'affichage simple du profil
                break;
        }
        
        // 3. Renvoi à la page unique du tableau de bord
        request.getRequestDispatcher("profil.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // La logique POST gère la mise à jour du profil (envoyée par le formulaire de profil.jsp)
        HttpSession session = request.getSession();
        Client client = (Client) session.getAttribute("user");
        
        if (client == null) {
            response.sendRedirect("connexion.jsp");
            return;
        }

        String email = request.getParameter("email");
        String ancienMotDePasse = request.getParameter("ancienMotDePasse");
        String nouveauMotDePasse = request.getParameter("nouveauMotDePasse");
        String confirmation = request.getParameter("confirmation");
        
        // Indiquer au JSP qu'on doit rester sur la section "profil" en cas d'erreur
        request.setAttribute("sectionActive", "profil"); 

        // Modification email
        client.setEmail(email);

        // Gestion du changement de mot de passe
        if (ancienMotDePasse != null && !ancienMotDePasse.isEmpty()) {
            
            if (!BCrypt.checkpw(ancienMotDePasse, client.getMotDePasse())) {
                request.setAttribute("erreur", "L'ancien mot de passe est incorrect.");
                request.getRequestDispatcher("profil.jsp").forward(request, response);
                return;
            }

            if (nouveauMotDePasse == null || nouveauMotDePasse.isEmpty() || !nouveauMotDePasse.equals(confirmation)) {
                request.setAttribute("erreur", "Le nouveau mot de passe et la confirmation ne correspondent pas.");
                request.getRequestDispatcher("profil.jsp").forward(request, response);
                return;
            }

            String hashed = BCrypt.hashpw(nouveauMotDePasse, BCrypt.gensalt());
            client.setMotDePasse(hashed);
        }

        // Mise à jour en base
        boolean updated = clientDAO.update(client);

        if (updated) {
            session.setAttribute("user", client); 
            request.setAttribute("message", "Profil mis à jour avec succès !");
        } else {
            request.setAttribute("erreur", "Erreur lors de la mise à jour du profil.");
        }
        
        // Retourne à profil.jsp pour afficher le statut et rester sur la section "profil"
        request.getRequestDispatcher("profil.jsp").forward(request, response);
    }
}