<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, dao.ProduitDAO, model.Produit" %>

<%
    // Vérification si utilisateur connecté
    boolean isConnected = session.getAttribute("user") != null;

    // Calcul du nombre total d'articles dans le panier
    int itemCount = 0;
    Object panierObj = session.getAttribute("panier");
    if (panierObj != null && panierObj instanceof java.util.Map) {
        java.util.Map<Integer, Integer> panier = (java.util.Map<Integer, Integer>) panierObj;
        for (Integer qte : panier.values()) {
            itemCount += qte;
        }
    }

    // Récupération du nom de l'utilisateur
    String userName = "";
    Object userObj = session.getAttribute("user");
    if (userObj != null) {
        userName = ((model.Client) userObj).getNom();
    }

    // Récupération des catégories
    ProduitDAO produitDAO = new ProduitDAO();
    List<String> categories = produitDAO.getCategories();
    String categorieSelectionnee = request.getParameter("categorie");
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>En-tête - Hermes Store</title>
    <link rel="stylesheet" href="header.css">
</head>
<body>
    <header class="header-container">
        <!-- Ligne du haut -->
        <div class="header-top">
            <div class="logo">
                <a href="clientdashboard.jsp">
                    <img src="images/H.png" alt="Hermes Store Logo" class="logo-hermes">
                </a>
            </div>

            <div class="search-bar">
                <form action="recherche" method="get" class="search-form-modern">
                    <select name="categorie_recherche" class="search-select">
                        <option value="all">Toutes</option>
                    </select>
                    <input type="text" name="terme_recherche" placeholder="Rechercher des produits, catégories..." class="search-input">
                    <button type="submit" class="search-button">🔍</button>
                </form>
            </div>

            <div class="user">
                <a href="<%= userObj != null ? "profil.jsp" : "connexion.jsp" %>" class="user-icon-link">
                    <img src="images/profile-icon.png" alt="Profil" class="icon-img">
                    <span><%= userObj != null ? userName : "Connexion" %></span>
                </a>
            </div>

            <div class="panier">
                <a href="panier.jsp" class="cart-icon-link">
                    <img src="images/panier.png" alt="Panier" class="icon-img">
                    <span>Panier (<%= itemCount %>)</span>
                </a>
            </div>
        </div>

        <hr class="separator-line">

        <!-- Catégories -->
        <nav class="header-categories">
            <a href="clientdashboard.jsp" class="all-categories">≡ Toutes les catégories</a>
            <% for(String cat : categories) { %>
                <a href="clientdashboard.jsp?categorie=<%= cat %>" 
                   class="<%= cat.equals(categorieSelectionnee) ? "selected" : "" %>">
                    <%= cat %>
                </a>
            <% } %>
        </nav>

        <hr class="separator-line">
    </header>
</body>
</html>
