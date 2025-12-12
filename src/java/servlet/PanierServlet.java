package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Produit;
import dao.ProduitDAO;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/PanierServlet")
public class PanierServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        // 🔹 Récupération ou création du panier (idProduit → quantite)
        Map<Integer, Integer> panier = (Map<Integer, Integer>) session.getAttribute("panier");
        if (panier == null) {
            panier = new HashMap<>();
        }

        // 🔹 Paramètres
        String action = request.getParameter("action");
        // L'action par défaut est souvent "ajouter" si elle vient d'une page produit,
        // mais pour une soumission depuis panier.jsp, elle sera "update" ou "delete"
        if (action == null || action.isEmpty()) action = "ajouter"; 

        String idProduitStr = request.getParameter("idProduit");
        String quantiteStr = request.getParameter("quantite");

        ProduitDAO produitDAO = new ProduitDAO();

        try {
            int idProduit = Integer.parseInt(idProduitStr);
            int quantite = 1; // valeur par défaut pour "ajouter"

            if (quantiteStr != null && !quantiteStr.isEmpty()) {
                quantite = Integer.parseInt(quantiteStr);
            }

            Produit produit = produitDAO.getProduitById(idProduit);
            if (produit == null) {
                session.setAttribute("message", "Produit introuvable !");
                // On redirige vers la page d'où vient la requête (le panier) pour rester dessus si possible
                String referer = request.getHeader("referer");
                response.sendRedirect(referer != null ? referer : "clientdashboard.jsp");
                return;
            }

            // 🔹 Actions disponibles
            switch (action) {
                case "ajouter":
                    int stockDisponible = produit.getStock();
                    int quantiteActuelle = panier.getOrDefault(idProduit, 0);
                    int nouvelleQuantite = quantiteActuelle + quantite;

                    if (nouvelleQuantite > stockDisponible) {
                        nouvelleQuantite = stockDisponible;
                        session.setAttribute("message", "Stock limité : quantité ajustée à " + stockDisponible);
                    } else {
                        session.setAttribute("message", "ok " + quantite + " x " + produit.getNom() + " ajouté(s) au panier !");
                    }
                    panier.put(idProduit, nouvelleQuantite);
                    break;

                case "update":
                    // ⭐️ NOUVELLE LOGIQUE POUR LA MISE À JOUR DE QUANTITÉ
                    int stockMax = produit.getStock();
                    if (quantite <= 0) {
                        // Si la quantité est 0 ou moins, on supprime le produit
                        panier.remove(idProduit);
                        session.setAttribute("message", "Produit supprimé du panier.");
                    } else if (quantite > stockMax) {
                        // Si la quantité est supérieure au stock, on ajuste
                        panier.put(idProduit, stockMax);
                        session.setAttribute("message", "Stock limité : quantité ajustée à " + stockMax);
                    } else {
                        // Mise à jour normale
                        panier.put(idProduit, quantite);
                        session.setAttribute("message", "Quantité de " + produit.getNom() + " mise à jour à " + quantite + ".");
                    }
                    break;
                    
                case "delete":
                    panier.remove(idProduit);
                    session.setAttribute("message", "Produit supprimé du panier !");
                    break;

                default:
                    session.setAttribute("message", "Action inconnue !");
                    break;
            }

            // 🔹 Sauvegarde du panier dans la session
            session.setAttribute("panier", panier);

        } catch (NumberFormatException e) {
            session.setAttribute("message", "Paramètres invalides !");
        }

        // 🔹 Redirection vers la page du panier pour voir les modifications
        // J'ai modifié la redirection pour qu'elle renvoie toujours vers panier.jsp 
        // ou utilise le referer si l'action vient d'une autre page (comme ajouter).
        // Si vous utilisez le panier comme modale sur clientdashboard.jsp, 
        // la redirection vers clientdashboard.jsp était correcte, mais je la généralise.
        String referer = request.getHeader("referer");
        if (action.equals("update") || action.equals("delete")) {
             // Si l'action vient du panier, on y retourne
             response.sendRedirect("panier.jsp"); 
        } else {
             // Sinon, on retourne à la page précédente (clientdashboard.jsp par exemple)
             response.sendRedirect(referer != null ? referer : "clientdashboard.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Pour les actions de suppression/mise à jour, on préfère doPost, 
        // mais pour la compatibilité, on renvoie à doPost.
        doPost(request, response);
    }
}