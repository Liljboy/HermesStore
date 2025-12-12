<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Produit, dao.ProduitDAO" %>
<%@ page import="java.text.DecimalFormat" %>

<%
    // Vérification de la session et du panier
    Map<Integer, Integer> panier = (Map<Integer, Integer>) session.getAttribute("panier");
    if (panier == null) panier = new HashMap<>();
    
    // Initialisation du DAO et calcul du total
    ProduitDAO produitDAO = new ProduitDAO();
    double total = 0.0;
    
    // Formatage pour l'affichage de la monnaie
    DecimalFormat df = new DecimalFormat("#,##0.00");
    
    // Déterminer si le panier est vide
    boolean isPanierVide = panier.isEmpty();
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Votre Panier - Hermès Stori</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/panier.css"> 
</head>
<body>

<div id="panier-modal" class="modal"> 
    <div class="modal-content">
        
        <h2>Votre panier</h2>
        
        <%
            // Affichage des messages de session
            String message = (String) session.getAttribute("message");
            if (message != null) {
                out.println("<p class='session-message'>" + message + "</p>");
                session.removeAttribute("message");
            }
        %>

        <%
            if (isPanierVide) {
        %>
            <p class="panier-vide">Votre panier est vide</p>
            
            <div class="total-section empty-cart-actions">
                <div class="actions full-width-actions">
                    <a href="clientdashboard.jsp" class="btn-retour btn-primary-style">
                        <i class="fa-solid fa-arrow-left"></i> Commencer les achats
                    </a>
                </div>
            </div>
            
        <%
            } else {
        %>
            
            <div class="panier-content-area"> 
                
                <div class="panier-liste-articles">
                    <%
                        for (Map.Entry<Integer, Integer> entry : panier.entrySet()) {
                            int idProd = entry.getKey();
                            int qte = entry.getValue();
                            Produit produit = produitDAO.getProduitById(idProd);
                            
                            if (produit != null) {
                                double sousTotal = produit.getPrix() * qte;
                                total += sousTotal;
                    %>
                            
                            <div class="panier-article-card"> 
                                
                                <div class="panier-article-item">
                                    
                                    <div class="article-gauche">
                                        <div class="article-image">
                                             <img src="<%= produit.getUrlImage() %>" alt="<%= produit.getNom() %>">
                                        </div>
                                        
                                        <div class="article-details">
                                            <h4 class="article-titre"><%= produit.getNom() %></h4>
                                            
                                            <p class="article-description"><%= produit.getDescription() != null ? produit.getDescription() : "Aucune description" %></p>
                                            <p class="article-prix-unitaire">Prix unitaire: HTG <%= df.format(produit.getPrix()) %></p>
                                            <p class="article-stock">En stock</p> 
                                            
                                            <div class="article-actions-row">
                                                
                                                <form action="PanierServlet" method="post" class="form-quantite">
                                                    <input type="hidden" name="action" value="update">
                                                    <input type="hidden" name="idProduit" value="<%= idProd %>">
                                                    <select name="quantite" class="quantite-select" onchange="this.form.submit()">
                                                        <% 
                                                            int maxStock = produit.getStock();
                                                            for (int i = 1; i <= maxStock; i++) { 
                                                        %>
                                                            <option value="<%= i %>" <%= (i == qte ? "selected" : "") %>><%= i %></option>
                                                        <% } %>
                                                    </select>
                                                </form>
                                                
                                                <span class="action-separator">|</span>
                                                
                                                <form action="PanierServlet" method="post" class="form-delete-inline">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="idProduit" value="<%= idProd %>">
                                                    <button type="submit" class="btn-text-action" title="Supprimer l’article">
                                                        <i class="fa-solid fa-trash-can"></i> Supprimer
                                                    </button>
                                                </form>
                                                
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="article-prix">
                                        <span class="sous-total-valeur">HTG <%= df.format(sousTotal) %></span>
                                    </div>

                                </div>
                            
                            </div> 
                            <%
                            }
                        }
                    %>
                </div>
                
            </div> 
            <div class="total-section">
                <h3>Total : <span>HTG <%= df.format(total) %></span></h3>
                <div class="actions">
                    <a href="commande.jsp" class="btn-checkout">
                        <i class="fa-solid fa-credit-card"></i> Passer à la caisse 
                    </a>
                    <a href="clientdashboard.jsp" class="btn-retour">
                        <i class="fa-solid fa-arrow-left"></i> Continuer les achats
                    </a>
                </div>
            </div>
        <%
            } // Fin du bloc else (panier non vide)
        %>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        const modal = document.getElementById("panier-modal");
        const cartOpeners = document.querySelectorAll(".cart-icon-link");

        function openPanierModal(e) {
            if (e) e.preventDefault();
            if (modal) {
                modal.style.display = "block";
                document.body.classList.add('modal-open'); 
            }
        }

        function closePanierModal() {
            if (modal) {
                modal.style.display = "none";
                document.body.classList.remove('modal-open');
            }
        }

        cartOpeners.forEach(btn => {
            btn.addEventListener("click", openPanierModal);
        });

        window.onclick = function(event) {
            if (event.target === modal) {
                closePanierModal();
            }
        };
        
        document.addEventListener('keydown', function(event) {
            if (event.key === "Escape" && modal.style.display === "block") {
                closePanierModal();
            }
        });
    });
</script>
</body>
</html>