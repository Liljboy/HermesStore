package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import model.Client;
import model.LigneCommande;
import model.Produit;
import dao.ProduitDAO;

import java.io.IOException;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/CommandeServlet")
public class CommandeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Uniquement pour récupérer les produits et calculer le total
    private final ProduitDAO produitDAO = new ProduitDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // --- 1. Vérifications de base (Session, Client, Panier) ---
        if (session == null) {
            response.sendRedirect("connexion.jsp?message=Session expirée.");
            return;
        }

        Client client = (Client) session.getAttribute("user");
        if (client == null) {
            response.sendRedirect("connexion.jsp?message=Veuillez vous identifier pour passer commande.");
            return;
        }
        int idClient = client.getIdClient();

        @SuppressWarnings("unchecked")
        Map<Integer, Integer> panier = (Map<Integer, Integer>) session.getAttribute("panier");
        if (panier == null || panier.isEmpty()) {
            session.setAttribute("message", "Votre panier est vide.");
            response.sendRedirect("commande.jsp");
            return;
        }

        // --- 2. Données formulaire et Calcul du total ---
        String adresseLivraison = request.getParameter("adresseLivraison");
        String modePaiement = request.getParameter("modePaiement");

        if (adresseLivraison == null || adresseLivraison.trim().isEmpty()
                || modePaiement == null || modePaiement.trim().isEmpty()) {
            session.setAttribute("message", "Veuillez saisir une adresse de livraison et choisir un mode de paiement.");
            response.sendRedirect("commande.jsp");
            return;
        }

        double montantTotal = 0.0;
        List<LigneCommande> lignesAStocker = new ArrayList<>();

        for (Map.Entry<Integer, Integer> entry : panier.entrySet()) {
            int idProduit = entry.getKey();
            int quantite = entry.getValue();
            Produit produit = produitDAO.getProduitById(idProduit);

            if (produit != null && quantite > 0) {
                montantTotal += produit.getPrix() * quantite;

                LigneCommande ligne = new LigneCommande();
                ligne.setIdProduit(idProduit);
                ligne.setQuantite(quantite);
                ligne.setPrixUnitaireCommande(produit.getPrix());
                lignesAStocker.add(ligne);
            }
        }

        if (montantTotal <= 0) {
            session.setAttribute("message", "Montant total invalide.");
            response.sendRedirect("commande.jsp");
            return;
        }

        // On stocke toutes les infos nécessaires pour l'insertion future
        session.setAttribute("client_id", idClient);
        session.setAttribute("adresse_livraison", adresseLivraison);
        session.setAttribute("mode_paiement", modePaiement);
        session.setAttribute("montantTotalCache", montantTotal);
        session.setAttribute("lignes_a_inserer", lignesAStocker);
        // Flag pour éviter double insertion en cas de refresh de message.jsp
        session.removeAttribute("commandeDejaInseree");

        // --- 3. Logique de Paiement (SANS ENREGISTREMENT EN DB) ---
        if ("MonCash".equalsIgnoreCase(modePaiement)) {

            // On génère un ID unique pour la transaction MonCash
            String moncashOrderId = "TXN-" + UUID.randomUUID().toString();

            // ID de commande "logique" pour suivre la transaction
            session.setAttribute("orderIdGenere", moncashOrderId);

            try {
                // Forward vers le Servlet MonCash (qui utilise "orderIdGenere" et "montantTotalCache")
                // Le MonCash Button devra te renvoyer ensuite vers message.jsp avec, si possible,
                // ?status=SUCCESS&transactionId=XXX
                request.getRequestDispatcher("/initiate-payment").forward(request, response);
            } catch (Exception fwEx) {
                fwEx.printStackTrace();
                session.setAttribute("message", "Erreur de communication avec le service de paiement.");
                response.sendRedirect("commande.jsp");
            }
            return;

        } else if ("Cash".equalsIgnoreCase(modePaiement)) {

            // Pour CASH : on va directement sur message.jsp
            // L'insertion se fera là-bas comme pour MonCash
            response.sendRedirect("message.jsp");
            return;

        } else {
            session.setAttribute("message", "Mode de paiement sélectionné non supporté.");
            response.sendRedirect("commande.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}
