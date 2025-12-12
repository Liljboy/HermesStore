<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, dao.ProduitDAO, model.Produit" %>
<%@ page import="dao.ProduitDAO, dao.CommandeDAO, dao.ClientDAO" %>
<%@ page import="model.Administrateur, model.Client" %>
<%@ page import="java.text.DecimalFormat, java.util.Map" %> 
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Client Dashboard - Hermes Store</title>
      
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

    <link rel="stylesheet" href="css/clientdashboard.css">
</head>
<body>

<%
    // ===============================================
    // 1. SCRIPTLET UNIQUE ET CENTRALISÉ
    // ===============================================
    
    // Initialisation des variables basées sur la session
    Object userObj = session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    
    String userName = "Connexion";
    String userDashboard = "connexion.jsp"; // Lien par défaut
    
    // Détermination du rôle et du tableau de bord
    if (userObj != null) {
        if ("client".equals(role) && userObj instanceof Client) {
            Client client = (Client) userObj;
            userName = client.getPrenom();
            userDashboard = "profil.jsp";
        } else if ("admin".equals(role) && userObj instanceof Administrateur) {
            Administrateur admin = (Administrateur) userObj;
            userName = "Admin - " + admin.getNom(); // Afficher le prénom de l'admin
            userDashboard = "ADM.jsp";
        } else {
             userName = "Utilisateur";
             userDashboard = "connexion.jsp";
        }
    }
    
    // Logique de panier (reste intact)
    int itemCount = 0;
    Object panierObj = session.getAttribute("panier");
    if (panierObj != null && panierObj instanceof java.util.Map) {
        java.util.Map<Integer, Integer> panier = (java.util.Map<Integer, Integer>) panierObj;
        for (Integer qte : panier.values()) {
            itemCount += qte;
        }
    }

    // --- LOGIQUE DE FILTRAGE PAR CATÉGORIE (CORRIGÉE) ---
    ProduitDAO produitDAO = new ProduitDAO();
    List<String> categories = produitDAO.getCategories();
    
    String categorieSelectionnee = request.getParameter("categorie");
    
    if (categorieSelectionnee == null || categorieSelectionnee.isEmpty() || categorieSelectionnee.equalsIgnoreCase("all") || categorieSelectionnee.equals("Toutes")) {
        categorieSelectionnee = "Toutes";
    }

    List<Produit> produitsFiltres;
    if (categorieSelectionnee.equalsIgnoreCase("Toutes")) {
        produitsFiltres = produitDAO.getAllProduits();
    } else {
        produitsFiltres = produitDAO.getProduitsParCategorie(categorieSelectionnee);
    }

    // Regroupement pour l'affichage par titre de catégorie
    Map<String, List<Produit>> produitsParCategorie = new LinkedHashMap<>();
    for (Produit p : produitsFiltres) {
        produitsParCategorie.computeIfAbsent(p.getCategorie(), k -> new ArrayList<>()).add(p);
    }
    // ----------------------------------------------------
%>

<header class="header-container">
 
    <div class="header-top">
        <div class="logo">
            <a href="clientdashboard.jsp">
                <img src="images/H-C.png" alt="Hermes Store Logo" class="logo-hermes">
            </a>
        </div>

        <div class="search-bar">
            <form action="recherche" method="get" class="search-form-modern" id="searchForm">
                <select name="categorie_recherche" class="search-select" id="categorieSelect">
                    <option value="all" <%= "Toutes".equalsIgnoreCase(categorieSelectionnee) ? "selected" : "" %>>Toutes</option>
                    <% 
                    for(String cat : categories) { 
                    %>
                        <option value="<%= cat %>" <%= cat.equalsIgnoreCase(categorieSelectionnee) ? "selected" : "" %>><%= cat %></option>
                    <% 
                    } 
                    %>
                </select>
                <input type="text" name="terme_recherche" placeholder="Rechercher des produits..." class="search-input">
                <button type="submit" class="search-button">
                    <i class="fa-solid fa-magnifying-glass"></i> 
                </button>
            </form>
        </div>

        <div class="user-panier-actions">
            
            <div class="user-account">
                 <a href="<%= userDashboard %>" class="user-icon-link">
                    <i class="fa-solid fa-user"></i> <span><%= userName %></span>
                </a>
            </div>
            
            <% if (userObj != null) { %>
            <div class="logout">
               <a href="/Amazon/deconnexion" class="logout-icon-link">
                    <i class="fa-solid fa-right-from-bracket"></i> <span>Déconnexion</span>
                </a>
            </div>
            <% } %>
            
            <div class="panier">
                <a href="panier.jsp" class="cart-icon-link">
                    <i class="fa-solid fa-cart-shopping"></i> <span>Panier (<%= itemCount %>)</span>
                </a>
            </div>
        </div>
    </div>

    <hr class="separator-line">

    <nav class="header-categories">
        <a href="clientdashboard.jsp" 
            class="all-categories <%= "Toutes".equalsIgnoreCase(categorieSelectionnee) ? "selected" : "" %>">
            <i class="fa-solid fa-bars"></i> Toutes les catégories
        </a>
        
        <% for(String cat : categories) { %>
            <a href="clientdashboard.jsp?categorie=<%= cat %>" 
                class="<%= cat.equals(categorieSelectionnee) ? "selected" : "" %>">
                <%= cat %>
            </a>
        <% } %>
    </nav>
</header>

<div class="conteneur-principal">
    

    
    <% if (produitsParCategorie.isEmpty()) { %>
        <p class="panier-vide" style="border: 2px dashed var(--hermes-bleu); color: var(--hermes-bleu); padding: 50px; text-align: center;">
            Aucun produit trouvé dans cette catégorie ou correspondant à votre recherche.
        </p>
    <% } %>

    <% for (Map.Entry<String, List<Produit>> entry : produitsParCategorie.entrySet()) { %>
        <h2 class="categorie-titre"><%= entry.getKey() %></h2>
        <div class="produits-liste">
            <% for (Produit produit : entry.getValue()) { %>
                <div class="produit-card">
                    <img src="<%= request.getContextPath() + "/" + produit.getUrlImage() %>"
                        alt="<%= produit.getNom() %>" class="produit-image">

                    <div class="produit-info-bas"> 
                        
                        <h3><%= produit.getNom() %></h3>
                        <p class="description"><%= produit.getDescription() %></p>
                        <p class="prix"><strong>HTG <%= String.format("%.2f", produit.getPrix()) %></strong></p>

                        <% if(produit.getStock() > 0) { %>
                            <form action="PanierServlet" method="post" class="ajout-panier-form">
                                <input type="hidden" name="idProduit" value="<%= produit.getIdProduit() %>">
                                <label for="quantite">Qté :</label>
                                <select name="quantite" class="quantite-select">
                                    <% for (int i = 1; i <= produit.getStock(); i++) { %>
                                        <option value="<%= i %>"><%= i %></option>
                                    <% } %>
                                </select>
                                <button type="submit" class="btn-ajouter">Ajouter au panier</button>
                            </form>
                        <% } else { %>
                            <p class="rupture-stock">Rupture de stock</p>
                        <% } %>
                    
                    </div> 
                </div>
            <% } %>
        </div>
    <% } %>
</div>

<div id="chatbot-container">
    <script src="//code.tidio.co/4cnp9tbqowfcktpft4ezdlmxsucufswh.js" async></script>
</div>

<footer class="main-footer">
    <div class="footer-content conteneur-principal">
        <div class="footer-section contact-info">
            <h3>Contactez-nous</h3>
            <p><i class="fa-solid fa-location-dot"></i>Fermathe 45, Port-au-Prince, Haïti</p>
            <p><i class="fa-solid fa-envelope"></i> support@hermesstore.ht</p>
            <p><i class="fa-solid fa-phone"></i> +509 39132019</p>
        </div>
        
        <div class="footer-section quick-links">
            <h3>Liens Rapides</h3>
            <ul>
                <li><a href="clientdashboard.jsp">Accueil</a></li>
                <li><a href="panier.jsp">Votre Panier</a></li>
                <li><a href="<%= userObj != null ? "profil.jsp" : "connexion.jsp" %>">Mon Compte</a></li> 
                <li><a href="#">Aide & FAQ</a></li>
            </ul>
        </div>
        
        <div class="footer-section social">
            <h3>Suivez-nous</h3>
            <div class="social-icons">
                <a href="#"><i class="fa-brands fa-facebook"></i></a>
                <a href="#"><i class="fa-brands fa-instagram"></i></a>
                <a href="#"><i class="fa-brands fa-x-twitter"></i></a>
            </div>
        </div>
    </div>
    
    <div class="footer-bottom">
        <p>&copy; <%= java.time.Year.now().getValue() %> Hermès Store. Tous droits réservés.</p>
    </div>
</footer>
    
    
    <script>
    document.addEventListener('DOMContentLoaded', function() {
        const categorieSelect = document.getElementById('categorieSelect');
        const searchForm = document.getElementById('searchForm');

        if (categorieSelect && searchForm) {
            categorieSelect.addEventListener('change', function() {
                // Vérifie si le champ de recherche est vide
                const searchInput = searchForm.querySelector('.search-input');
                
                // Si l'utilisateur sélectionne une catégorie ET que le champ de recherche est vide,
                // nous traitons cela comme un filtre simple.
                if (searchInput.value.trim() === '') {
                    // Pour filtrer par catégorie sans terme de recherche, nous allons rediriger 
                    // vers la même page clientdashboard.jsp avec le paramètre 'categorie'
                    
                    // Récupérer la valeur sélectionnée
                    const selectedCategory = categorieSelect.value;
                    
                    // Rediriger vers la page d'accueil avec le paramètre de catégorie
                    if (selectedCategory === 'all') {
                        window.location.href = 'clientdashboard.jsp';
                    } else {
                        // Utilise le même mécanisme de filtrage que votre barre de navigation
                        window.location.href = 'clientdashboard.jsp?categorie=' + encodeURIComponent(selectedCategory);
                    }
                    
                    // Nous empêchons la soumission du formulaire original (qui irait vers "recherche")
                    return; 
                }
                
                // Si l'utilisateur a tapé quelque chose ET change la catégorie, on soumet le formulaire "recherche"
                searchForm.submit();
            });
        }
    });
</script>
</body>
</html>
