<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Produit, model.Commande, model.Client" %>
<%@ page import="dao.ProduitDAO, dao.CommandeDAO, dao.ClientDAO" %>

<%
    // ===========================================
    // 1. Récupération des données (Modele 1 pour l'autonomie)
    // ===========================================
    // Note: Ces DAO sont appelés pour chaque section dans le corps du HTML pour simuler l'approche de votre code.
    // Pour une meilleure pratique, les appels devraient être regroupés ici ou dans un Servlet.

    // Messages dynamiques
    String success = request.getParameter("success");
    String error = request.getParameter("error");
    
    // Pour que le produitDAO soit disponible même s'il n'est pas appelé au début.
    ProduitDAO produitDAO = new ProduitDAO();
    List<Produit> produits = produitDAO.getAllProduits();
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Dashboard E-commerce - ABM</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    
    <style>
        /* ===========================================
           VARIABLES GLOBALES (Thème Hermes pour cohérence)
           =========================================== */
        :root {
            --hermes-bleu: #0A3962;       /* Bleu foncé principal (Sidebar) */
            --hermes-or: #FFC400;        /* Or principal (Accents/Actions) */
            --fond-page: #f4f7f9;        /* Fond de page général */
            --texte-fonce: #333333;
            --gris-bordure: #e0e0e0;
            --ombre-douce: 0 4px 12px rgba(0, 0, 0, 0.08);
            --btn-delete-bg: #c9302c;    /* Rouge pour suppression */
            --btn-delete-hover: #a12c26;
        }

        /* ===========================================
           1. LAYOUT ET BASE
           =========================================== */
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background-color: var(--fond-page);
        }
        
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }
        
        /* Sidebar (Menu Latéral) */
        .sidebar {
            width: 250px;
            background-color: var(--hermes-bleu);
            color: white;
            padding: 20px 0;
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.2);
            flex-shrink: 0;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
        }
        
        .logo {
            padding: 10px 20px 30px;
            font-size: 1.5em;
            font-weight: 700;
            color: var(--hermes-or);
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .main-nav ul {
            list-style: none;
            padding: 0;
        }

        .main-nav li a {
            display: flex;
            align-items: center;
            padding: 15px 20px;
            text-decoration: none;
            color: white;
            transition: background-color 0.3s;
        }

        .main-nav li a:hover, .main-nav li a.active {
            background-color: #1a517c;
            border-left: 5px solid var(--hermes-or);
            padding-left: 15px;
            font-weight: 600;
        }
        
        .main-nav li .icon {
            margin-right: 15px;
            width: 20px;
            text-align: center;
        }
        
        /* Sous-menu (Settings) */
        .submenu {
            list-style: none;
            padding: 0 0 0 20px;
            margin: 0;
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.3s ease-in-out;
            background-color: #082d4d; /* Couleur légèrement plus foncée */
        }
        .submenu.show {
            max-height: 200px; /* Taille suffisante pour afficher les liens */
        }
        .submenu a {
            padding: 10px 20px !important;
            font-size: 0.95em;
            border-left: none !important;
        }

        /* Contenu Principal */
        .main-content {
            flex-grow: 1;
            padding: 30px;
            margin-left: 250px; /* Décalage pour le menu fixe */
        }
        
        /* Headers et Cards */
        h1 {
            color: var(--hermes-bleu);
            margin-bottom: 25px;
            border-bottom: 2px solid var(--gris-bordure);
            padding-bottom: 10px;
            font-size: 1.8em;
            font-weight: 700;
        }
        
        .card {
            background: white;
            padding: 30px; 
            border-radius: 12px; 
            box-shadow: var(--ombre-douce);
            margin-bottom: 30px;
        }
        
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        /* ===========================================
           2. FORMULAIRES ET BOUTONS (ABM)
           =========================================== */
        
        /* Boutons d'Action (Ajouter, Modifier, Supprimer) */
        .btn {
            background-color: var(--hermes-or);
            color: var(--hermes-bleu);
            border: none;
            padding: 8px 16px;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            transition: background-color 0.3s;
        }
        .btn:hover { background-color: #f0b800; } 
        
        .btn-delete {
            background-color: var(--btn-delete-bg);
            color: white;
            padding: 8px 10px;
            margin-left: 5px;
            font-weight: 400;
        }
        .btn-delete:hover { background-color: var(--btn-delete-hover); }

        /* Formulaires d'ajout/modification */
        #formAjoutProduit {
            background-color: #ffffff;
            padding: 25px 35px;
            margin-top: 30px;
            border: 1px solid var(--gris-bordure);
        }

        #formAjoutProduit h2 {
            text-align: center;
            color: var(--hermes-bleu);
            margin-bottom: 25px;
        }
        
        label {
            display: block;
            font-weight: 600;
            margin-bottom: 6px;
            color: var(--texte-fonce);
        }
        
        input[type="text"], input[type="number"], textarea {
            width: 100%;
            padding: 10px 12px;
            margin-bottom: 16px;
            border: 1px solid var(--gris-bordure);
            border-radius: 6px;
            box-sizing: border-box;
        }
        
        /* ===========================================
           3. TABLEAUX
           =========================================== */
        table { 
            width:100%; 
            border-collapse: collapse; 
            margin-top:20px;
            background: white;
        }
        th, td { 
            padding:12px 10px; 
            text-align:center; 
            border-bottom:1px solid #f0f0f0; 
            color: var(--texte-fonce);
        }
        th { 
            background-color: var(--hermes-bleu); 
            color:white; 
            text-transform: uppercase;
            font-size: 0.9em;
        }
        tr:hover { background-color:#f9f9f9; }
        
        img { 
            width:80px; 
            height:80px; 
            object-fit:cover; 
            border-radius:6px;
            border: 1px solid #eee;
        }
        
        /* ===========================================
           4. MESSAGES ET UTILITAIRES
           =========================================== */
        .hidden { display: none; }
        
        .success-msg, .error-msg {
            padding: 15px;
            border-radius: 8px; 
            margin-bottom: 20px;
            font-weight: 600;
            display: flex;
            align-items: center;
        }
        
        .success-msg {
            background-color: #e8f5e9; 
            color: #388e3c; 
            border: 1px solid #c8e6c9;
        }
        .error-msg {
            background-color: #ffebee;
            color: var(--btn-delete-bg);
            border: 1px solid var(--btn-delete-bg);
        }
        
        #searchCommande, #searchClient {
            width: 250px;
            padding: 10px;
            border: 1px solid var(--gris-bordure);
            border-radius: 6px;
        }
    </style>

    <script>
        // Changement de section avec un "switch" simple
        function afficherSection(section) {
            ["produitSection","commandeSection","clientSection"].forEach(id=>{
                const elem = document.getElementById(id);
                if (elem) elem.classList.add("hidden");
            });
            const target = document.getElementById(section);
            if (target) target.classList.remove("hidden");
            
            // Met à jour l'onglet actif dans la sidebar (Ajouté pour la cohérence du design)
            document.querySelectorAll('.main-nav li a').forEach(a => {
                a.classList.remove('active');
                if (a.getAttribute('onclick') && a.getAttribute('onclick').includes(section)) {
                    a.classList.add('active');
                }
            });
        }

        function toggleFormulaire() {
            document.getElementById("formAjoutProduit").classList.toggle("hidden");
        }
        
        function confirmDelete(nom) {
            return confirm("Voulez-vous vraiment supprimer " + nom + " ?");
        }
        
        // Filtrage en direct
        function filterTable(inputId, tableId) {
            const filter = document.getElementById(inputId).value.toLowerCase();
            const rows = document.querySelectorAll("#" + tableId + " tr");
            // Commence l'itération à 1 pour sauter l'en-tête (thead) s'il y en a un.
            for (let i = 1; i < rows.length; i++) {
                const row = rows[i];
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(filter) ? "" : "none";
            }
        }
        
        // Gestion du sous-menu Settings
        document.addEventListener('DOMContentLoaded', () => {
            const settingsBtn = document.querySelector('.settings-btn');
            const submenu = document.querySelector('.submenu');
            const produitSection = document.getElementById("produitSection");
            const activeLink = document.querySelector('.main-nav li a.active');

            // Afficher la section produits par défaut
            document.getElementById("commandeSection").classList.add("hidden");
            document.getElementById("clientSection").classList.add("hidden");
            if (produitSection) produitSection.classList.remove("hidden");

            if (settingsBtn) {
                settingsBtn.addEventListener('click', function(e) {
                    e.preventDefault();
                    submenu.classList.toggle('show');
                });
            }

            document.addEventListener('click', function(e) {
                if (settingsBtn && submenu && !settingsBtn.contains(e.target) && !submenu.contains(e.target)) {
                    submenu.classList.remove('show');
                }
            });
        });
    </script>
</head>

<body>
    <div class="dashboard-container">
        <aside class="sidebar">
            <div class="logo">JD Dashboard</div>
            <nav class="main-nav">
                <ul>
                <li><a href="#"><span class="icon">📊</span> Analytics</a></li>
                    <li><a href="#" onclick="afficherSection('commandeSection')"><span class="icon">🛒</span> Commandes</a></li>
                    <li><a href="#"><span class="icon">🏠</span> Dashboard</a></li>
                    
                    <li><a href="#" onclick="afficherSection('produitSection')" class="active"><span class="icon">📦</span> Produits</a></li>
                    
                    <li><a href="#"  onclick="afficherSection('clientSection')"><span class="icon">👥</span> Clients</a></li>
                     <li class="settings-item">
                        <a href="#" class="settings-btn"><span class="icon">⚙️</span> Settings</a>
                        <ul class="submenu">
                            <li><a href="clientdashboard.jsp">Voir page client</a></li>
                            <li><a href="admin_inscription.jsp">Enregistrer un administrateur</a></li>
                            <li><a href="#">Voir mes infos personnelles</a></li>
                        </ul>
                    </li>
                </ul>
            </nav>
        </aside>

        <main class="main-content">
            
            <div id="produitSection" class="card">
                <header class="header">
                    <h1>Gestion des Produits</h1>
                    <div class="actions">
                        <button class="btn" onclick="toggleFormulaire()">
                            <i class="fa-solid fa-plus"></i> Ajouter un produit
                        </button>
                    </div>
                </header>
                
                <div id="formAjoutProduit" class="hidden">
                    <h2>Ajouter un nouveau produit</h2>
                    <form action="ajouterProduit" method="post">
                        <label>Nom du produit :</label><input type="text" name="nom" required>
                        <label>Catégorie :</label><input type="text" name="categorie" required>
                        <label>Description :</label><textarea name="description"></textarea>
                        <label>Prix (€) :</label><input type="number" step="0.01" name="prix" required>
                        <label>Stock :</label><input type="number" name="stock" required>
                        <label>URL Image :</label><input type="text" name="urlImage" placeholder="Ex: images/produit1.jpg">
                        <button type="submit" class="btn">💾 Enregistrer</button>
                    </form>
                </div>

                <div class="card-list">
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th><th>Nom du Produit</th><th>Catégorie</th>
                                <th>Prix (€)</th><th>Quantité</th><th>Image</th><th>Actions</th>
                            </tr>
                        </thead>
                        <tbody id="produitTable">
                            <%
                                // Remplacé par l'objet 'produits' défini en haut du fichier
                                if (produits != null && !produits.isEmpty()) {
                                    for (Produit p : produits) {
                            %>
                            <tr>
                                <td><%= p.getIdProduit() %></td>
                                <td><%= p.getNom() %></td>
                                <td><%= p.getCategorie() %></td>
                                <td><%= p.getPrix() %></td>
                                <td><%= p.getStock() %></td>
                                <td>
                                    <% if (p.getUrlImage() != null && !p.getUrlImage().isEmpty()) { %>
                                        <img src="<%= p.getUrlImage() %>" alt="Image du produit">
                                    <% } else { %>
                                        Pas d'image
                                    <% } %>
                                </td>
                                <td>
                                    <button class="btn" onclick="window.location.href='modifierProduit?id=<%=p.getIdProduit()%>'">✏️</button>
                                    <button class="btn btn-delete" onclick="if(confirmDelete('<%=p.getNom()%>')) window.location.href='supprimerProduit?id=<%=p.getIdProduit()%>'">🗑️</button>
                                </td>
                            </tr>
                            <%
                                    }
                                } else {
                            %>
                            <tr><td colspan="7" style="text-align:center; font-style:italic; color:#777;">Aucun produit trouvé.</td></tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div id="commandeSection" class="card hidden">
                <%
                    CommandeDAO commandeDAO = new CommandeDAO();
                    List<Commande> commandes = commandeDAO.getAllCommandes();
                %>
                <header class="header">
                    <h1>Liste des Commandes</h1>
                    <div class="actions">
                        <input type="text" id="searchCommande" placeholder="🔍 Rechercher une commande..." onkeyup="filterTable('searchCommande','commandeTable')">
                    </div>
                </header>

                <table>
                    <thead>
                        <tr>
                            <th>ID Commande</th><th>Client (ID)</th><th>Date</th>
                            <th>Montant Total (€)</th><th>Adresse</th><th>Mode de Paiement</th>
                        </tr>
                    </thead>
                    <tbody id="commandeTable">
                        <%
                            for (Commande c : commandes) {
                        %>
                        <tr>
                            <td><%= c.getIdCommande() %></td>
                            <td><%= c.getIdClient() %></td>
                            <td><%= c.getDateCommande() %></td>
                            <td><%= c.getMontantTotal() %></td>
                            <td><%= c.getAdresseLivraison() %></td>
                            <td><%= c.getModePaiement() %></td>
                        </tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>
            
            <div id="clientSection" class="card hidden">
                <%
                    ClientDAO clientDAO = new ClientDAO();
                    List<Client> clients = clientDAO.getAll();
                %>
                <header class="header">
                    <h1>Liste des Clients</h1>
                    <div class="actions">
                        <input type="text" id="searchClient" placeholder="🔍 Rechercher un client..." onkeyup="filterTable('searchClient','clientTable')">
                    </div>
                </header>

                <div id="messages">
                    <% if ("suppression_ok".equals(success)) { %>
                        <div class="success-msg">✅ Client supprimé avec succès !</div>
                    <% } else if (error != null) { %>
                        <div class="error-msg">⚠️ Erreur : <%= error %></div>
                    <% } %>
                </div>

                <table>
                    <thead>
                        <tr>
                            <th>ID</th><th>Prénom</th><th>Nom</th><th>Email</th>
                            <th>Téléphone</th><th>Date d'inscription</th><th>Action</th>
                        </tr>
                    </thead>

                    <tbody id="clientTable">
                        <%
                            for (Client c : clients) {
                        %>
                        <tr>
                            <td><%= c.getIdClient() %></td>
                            <td><%= c.getPrenom() %></td>
                            <td><%= c.getNom() %></td>
                            <td><%= c.getEmail() %></td>
                            <td><%= c.getTelephone() %></td>
                            <td><%= c.getDateInscription() %></td>
                            <td>
                                <form action="supprimerClient" method="post" 
                                        onsubmit="return confirmDelete('<%= c.getPrenom() + " " + c.getNom() %>');">
                                    <input type="hidden" name="id" value="<%= c.getIdClient() %>">
                                    <button type="submit" class="btn btn-delete">🗑️Supprimer</button>
                                </form>
                            </td>
                        </tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>
            </div>

        </main>
    </div>
</body>
</html>