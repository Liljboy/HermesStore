<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Produit, dao.ProduitDAO" %>
<%@ page import="model.Client" %>
<%@ page import="java.util.Locale" %>

<%
    // ==========================================================
    // 🚩 BLOC JAVA : Récupération et Calculs
    // ==========================================================
    Object user = session.getAttribute("user");
    boolean isConnected = user != null;

    // 1. Redirection si non connecté
    if (!isConnected) {
        response.sendRedirect("connexion.jsp");
        return;
    }
    
    Client client = (Client) user;
    int idClient = client.getIdClient();

    // 2. Vérification du statut de la commande (pour l'affichage conditionnel)
    String commandeSucces = (String) session.getAttribute("commandeSucces");
    String messageConfirmation = (String) session.getAttribute("messageConfirmation");
    
    // Si la commande est un succès, on retire les attributs après les avoir lus
    if ("true".equals(commandeSucces)) {
        session.removeAttribute("commandeSucces");
        session.removeAttribute("messageConfirmation");
    }

    // 3. Récupération du panier
    Map<Integer, Integer> panier = (Map<Integer, Integer>) session.getAttribute("panier");
    
    // Redirection si panier vide (sauf si l'utilisateur vient de passer une commande réussie)
    if (panier == null || panier.isEmpty()) {
        if (!"true".equals(commandeSucces)) {
            response.sendRedirect("panier.jsp");
            return;
        }
    }
    
    // 4. Calcul du Total
    ProduitDAO produitDAO = new ProduitDAO();
    double total = 0.0;
    
    if (panier != null) {
        for (Map.Entry<Integer, Integer> entry : panier.entrySet()) {
            Produit produit = produitDAO.getProduitById(entry.getKey());
            if (produit != null) {
                total += produit.getPrix() * entry.getValue();
            }
        }
    }
    
    // 5. Déclaration de totalStr et totalAffichageStr
    String totalStr = String.format(Locale.US, "%.2f", total);
    String totalAffichageStr = String.format(Locale.FRANCE, "%.2f", total);
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Finaliser la Commande</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/commande.css">
</head>
<body>

<%
    // ==========================================================
    // 🚩 AFFICHAGE CONDITIONNEL : Succès Commande
    // ==========================================================
    if ("true".equals(commandeSucces) && messageConfirmation != null) {
%>
    <div class="confirmation-container-final">
        <div class="confirmation-box">
            <i class="fas fa-check-circle confirmation-icon"></i>
            <h2>Commande Terminée avec Succès !</h2>
            
            <p class="confirmation-message-text"><%= messageConfirmation %></p>
            
            <p class="confirmation-instruction">
                Merci de votre confiance. Vous pouvez maintenant consulter vos commandes en cours.
            </p>
            
            <a href="clientdashboard.jsp" class="btn-dashboard-final">
                <i class="fas fa-tachometer-alt"></i> Aller à mon Tableau de Bord
            </a>
            
            <a href="index.jsp" class="btn-home">
                <i class="fas fa-home"></i> Continuer vos achats
            </a>
            
        </div>
    </div>

<%
    } else {    // Affichage du Formulaire de Commande
%>

    <div class="checkout-container">
        <header class="checkout-header">
            <h1>Finaliser ma commande</h1>
            <p>Veuillez vérifier les détails et indiquer l'adresse de livraison.</p>
        </header>

        <div class="content-wrapper">
            
            <section class="checkout-form-section">
                <h2><i class="fas fa-shipping-fast"></i> Livraison & Paiement</h2>
                
                <form action="CommandeServlet" method="post" class="commande-form" id="commandeForm">
                    <input type="hidden" name="idClient" value="<%= idClient %>">
                    <input type="hidden" name="montantTotal" id="montantTotalInput" value="<%= totalStr %>">
                    
                    <div class="form-group">
                        <label for="adresseLivraison">Adresse de livraison complète *</label>
                        <textarea name="adresseLivraison" id="adresseLivraison" rows="4" required placeholder="Ex: 12 Rue des Oliviers, Pétion-Ville, Haïti..."></textarea>
                    </div>
                    
                    <div class="payment-method-selection">
                        <%-- Le titre "Mode de paiement :" est supprimé --%>
                        
                        <%-- MonCash est la seule option de paiement (le radio est toujours utile pour le servlet) --%>
                        <label class="payment-option card-moncash" id="moncashOption">
                            <input type="radio" name="modePaiement" value="MonCash" checked class="hidden-radio">
                            <img src="images/MC_button_fr.png" alt="Payer avec MonCash" class="moncash-full-logo">
                            <span class="payment-label-text">Mon Cash</span> 
                        </label>
                    </div>      
                    
                    <%-- 🚩 Conteneur pour aligner les boutons côte à côte --%>
                    <div class="action-buttons">
                        
                        <%-- 🚩 MonCash devient le bouton principal de soumission --%>
                        <div class="moncash-submit-wrapper" id="moncashSubmitButton">
                            <img src="images/MC_button_fr.png" alt="Payer avec MonCash" class="moncash-full-logo-submit">
                        </div>

                        <%-- 🚩 Le bouton "Retourner au panier" --%>
                        <a href="panier.jsp" class="back-to-cart button-style-retour">
                            <i class="fas fa-arrow-left"></i> Retourner au panier
                        </a>
                    </div>
                </form>
            </section>

            <section class="order-summary card">
                <h2><i class="fas fa-shopping-cart"></i> Récapitulatif</h2>
                <div class="items-list-container">
                    <table class="items-table">
                        <thead>
                            <tr>
                                <th class="item-name-col">Produit</th>
                                <th>Qté</th>
                                <th class="text-right">Sous-total</th>
                            </tr>
                        </thead>
                        <tbody>
                        <%
                            // Re-calcul pour l'affichage (avec Locale.FRANCE pour la virgule)
                            for (Map.Entry<Integer, Integer> entry : panier.entrySet()) {
                                int idProd = entry.getKey();
                                int qte = entry.getValue();
                                Produit produit = produitDAO.getProduitById(idProd);
                                if (produit != null) {
                                    double sousTotal = produit.getPrix() * qte;
                        %>
                                <tr>
                                    <td class="item-name-col"><%= produit.getNom() %></td>
                                    <td><%= qte %></td>
                                    <td class="text-right">HTG <%= String.format(Locale.FRANCE, "%.2f", sousTotal) %></td>
                                </tr>
                        <%
                                }
                            }
                        %>
                        </tbody>
                    </table>
                </div>

                <div class="total-bar">
                    <span class="total-label">Total à payer</span>
                    <span class="total-amount">HTG <%= totalAffichageStr %></span>
                </div>
                
                <p class="note-frais-livraison">Les frais de livraison seront ajoutés par la suite par l'administrateur.</p>

            </section>
        </div>
    </div>

<% } %>

<%-- 🚩 SCRIPT JAVASCRIPT pour soumettre le formulaire en cliquant sur l'image MonCash --%>
<script>
    document.getElementById('moncashSubmitButton').addEventListener('click', function() {
        // Soumet le formulaire lorsque l'utilisateur clique sur le bouton MonCash
        document.getElementById('commandeForm').submit();
    });
</script>

</body>
</html>