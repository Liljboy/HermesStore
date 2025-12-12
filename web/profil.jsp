<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Client"%>
<%@ page import="java.util.List, model.Commande, model.LigneCommande" %>
<%@ page import="java.text.DecimalFormat, java.util.Map" %>

<%
    Client client = (Client) session.getAttribute("user");
    if (client == null) {
        response.sendRedirect("connexion.jsp");
        return;
    }
    
    // Récupère la section active depuis le Servlet
    String section = (String) request.getAttribute("sectionActive");
    if (section == null) section = "profil"; // Par défaut si la page est chargée directement
    
    // Formatage pour la monnaie (HTG)
    DecimalFormat df = new DecimalFormat("#,##0.00");
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Tableau de Bord - Hermes Store</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="css/profil.css"> 
</head>
<body>

<div class="dashboard-wrapper">
    
    <aside class="sidebar-menu">
        <div class="user-info-mini">
            <i class="fa-solid fa-user-circle"></i>
            <h4>Bonjour, <%= client.getPrenom() %></h4>
        </div>
        
        <nav class="dashboard-nav">
            <ul>
                <li class="<%= section.equals("profil") ? "active" : "" %>">
                    <a href="ProfilServlet?action=profil">
                        <i class="fa-solid fa-id-card"></i> <span>Mon Profil</span>
                    </a>
                </li>
                
                <li class="<%= section.equals("commandes") ? "active" : "" %>">
                    <a href="ProfilServlet?action=commandes">
                        <i class="fa-solid fa-box-open"></i> <span>Mes Commandes</span>
                    </a>
                </li>
                
                <li class="deconnexion">
                    <a href="deconnexion">
                        <i class="fa-solid fa-sign-out-alt"></i> <span>Déconnexion</span>
                    </a>
                </li>
            </ul>
        </nav>
        <div class="back-to-shop">
            <a href="clientdashboard.jsp"><i class="fa-solid fa-arrow-left"></i> Retour aux achats</a>
        </div>
    </aside>

    <main class="dashboard-content-area">
        <h1>
            <% if (section.equals("commandes")) { %>
                <i class="fa-solid fa-box-open"></i> Historique des Commandes
            <% } else { %>
                <i class="fa-solid fa-id-card"></i> Gestion de Profil
            <% } %>
        </h1>
        
        <% 
            String message = (String) request.getAttribute("message");
            String erreur = (String) request.getAttribute("erreur");
            if (message != null) { %>
                <p class="message-succes"><i class="fa-solid fa-check-circle"></i> <%= message %></p>
            <% } else if (erreur != null) { %>
                <p class="message-erreur"><i class="fa-solid fa-times-circle"></i> <%= erreur %></p>
            <% } 
        %>

        <div class="content-section">
        <% 
            /* ==========================================================
               AFFICHER LA SECTION PROFIL
               ========================================================== */
            if (section.equals("profil")) {
        %>
            
            <div class="profil-details-card">
                 <h3>Informations personnelles</h3>
                 <p><strong>Nom :</strong> <%= client.getNom() %></p>
                 <p><strong>Prénom :</strong> <%= client.getPrenom() %></p>
                 <p><strong>Téléphone :</strong> <%= client.getTelephone() %></p>
                 <p><strong>Email :</strong> <%= client.getEmail() %></p>
            </div>
            
            <hr>

            <div class="profil-form-card">
                 <h3>Modifier mes informations / Mot de passe</h3>
                 <form action="ProfilServlet" method="post">
                     <div class="groupe-champ">
                         <label for="email">Nouvel email :</label>
                         <input type="email" id="email" name="email" value="<%= client.getEmail() %>" required>
                     </div>

                     <h4>Changer le mot de passe</h4>
                     <div class="groupe-champ">
                         <label for="ancienMotDePasse">Ancien mot de passe :</label>
                         <input type="password" id="ancienMotDePasse" name="ancienMotDePasse">
                     </div>

                     <div class="groupe-champ">
                         <label for="nouveauMotDePasse">Nouveau mot de passe :</label>
                         <input type="password" id="nouveauMotDePasse" name="nouveauMotDePasse">
                     </div>

                     <div class="groupe-champ">
                         <label for="confirmation">Confirmer le nouveau mot de passe :</label>
                         <input type="password" id="confirmation" name="confirmation">
                     </div>

                     <button type="submit" class="btn-modifier">
                        <i class="fa-solid fa-save"></i> Mettre à jour
                     </button>
                 </form>
            </div>

        <% 
            /* ==========================================================
               AFFICHER LA SECTION COMMANDES
               ========================================================== */
            } else if (section.equals("commandes")) {
                
                // Récupération des données mises en place par le doGet du ProfilServlet
                List<Commande> commandes = (List<Commande>) request.getAttribute("commandesClient");
                Map<Integer, List<LigneCommande>> lignesParCommande = (Map<Integer, List<LigneCommande>>) request.getAttribute("lignesParCommande");

                if (commandes != null && !commandes.isEmpty()) {
        %>
                <div class="commandes-list">
                    <% for (Commande cmd : commandes) { %>
                        <div class="commande-card">
                            <div class="commande-header">
                                <h4>Commande n°<%= cmd.getIdCommande() %></h4>
                                <span>Date : <%= cmd.getDateCommande() %></span>
                            </div>
                            
                            <div class="commande-details-summary">
                                <p><strong>Adresse de livraison :</strong> <%= cmd.getAdresseLivraison() %></p>
                                <p><strong>Mode de Paiement :</strong> <%= cmd.getModePaiement() %></p>
                                <p><strong>Statut :</strong> <%= cmd.getStatutCommande() %></p>
                                <p class="commande-total">
                                    <i class="fa-solid fa-receipt"></i> Total Payé : 
                                    **HTG <%= df.format(cmd.getMontantTotal()) %>**
                                </p>
                            </div>

                            <table class="commande-articles-table">
                                <thead>
                                    <tr>
                                        <th>Produit</th>
                                        <th>Quantité</th>
                                        <th>Prix Unitaire (HTG)</th>
                                        <th>Sous-Total (HTG)</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        List<LigneCommande> lignes = lignesParCommande.get(cmd.getIdCommande());
                                        if (lignes != null) {
                                            for (LigneCommande ligne : lignes) { 
                                    %>
                                                <tr>
                                                    <td><%= ligne.getNomProduit() %></td>
                                                    <td><%= ligne.getQuantite() %></td>
                                                    <td><%= df.format(ligne.getPrixUnitaireCommande()) %></td>
                                                    <td><%= df.format(ligne.getPrixUnitaireCommande() * ligne.getQuantite()) %></td>
                                                </tr>
                                    <%
                                            }
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    <% } %>
                </div>
        <%
                } else {
        %>
                    <p class="empty-message"><i class="fa-solid fa-info-circle"></i> Vous n'avez pas encore passé de commandes.</p>
        <%
                }
            }
            /* ==========================================================
               FIN DES SECTIONS
               ========================================================== */
        %>
        </div>
        
    </main>

</div>

</body>
</html>