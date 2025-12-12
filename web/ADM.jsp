<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Produit, model.Commande, model.Client" %>
<%@ page import="dao.ProduitDAO, dao.CommandeDAO, dao.ClientDAO" %>
<%@ page import="model.Administrateur" %> <%-- ⬅️ NOUVEAU: Import de la classe Administrateur --%>
 

<%
    // ===========================================
    // 1. VÉRIFICATION DU RÔLE ET RÉCUPÉRATION ADMIN
    // ===========================================
    Object user = session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    Administrateur admin = null;
    
    // Si l'utilisateur n'est pas connecté ou n'est pas admin, on redirige
    if (user == null || !"admin".equals(role)) {
        response.sendRedirect("connexion.jsp");
        return;
    }
    
    // Le cast est maintenant sécurisé
    admin = (Administrateur) user;
    
    // ===========================================
    // 2. Récupération des données pour l'affichage initial
    // ===========================================
    ProduitDAO produitDAO = new ProduitDAO();
    List<Produit> produits = produitDAO.getAllProduits();

    // Messages dynamiques (Peuvent venir du Servlet AdminProfilServlet)
    String success = request.getParameter("success");
    String error = request.getParameter("error");
    
    // Utiliser l'attribut du Servlet si défini (pour le cas du POST/Redirect/GET)
    if (request.getAttribute("success") != null) {
        success = (String) request.getAttribute("success");
    }
    if (request.getAttribute("error") != null) {
        error = (String) request.getAttribute("error");
    }
    
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Dashboard E-commerce - ABM Complet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        /* (*** BLOC STYLE ENTIER REPRODUIT ICI ***) */
        /* ===========================================
           VARIABLES GLOBALES (Thème Hermes pour cohérence)
           =========================================== */
        :root {
            --hermes-bleu: #0A3962;
            --hermes-or: #FFC400;
            --fond-page: #f4f7f9;
            --texte-fonce: #333333;
            --gris-bordure: #e0e0e0;
            --ombre-douce: 0 4px 12px rgba(0, 0, 0, 0.08);
            --btn-delete-bg: #c9302c;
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
        
        .user-info-mini {
            text-align: center;
            padding: 10px 20px 30px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .user-info-mini i {
            font-size: 40px;
            color: var(--hermes-or); 
            margin-bottom: 10px;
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
            background-color: #082d4d;
        }
        .submenu.show {
            max-height: 200px; 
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
            margin-left: 250px;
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
        
        input[type="text"], input[type="number"], textarea, input[type="email"], input[type="password"] {
            width: 100%;
            padding: 10px 12px;
            margin-bottom: 16px;
            border: 1px solid var(--gris-bordure);
            border-radius: 6px;
            box-sizing: border-box;
        }
        
        /* Styles spécifiques au Profil Admin/Client */
        .profil-details-card, .profil-form-card {
            border: 1px solid var(--gris-bordure);
            border-radius: 8px;
            margin-bottom: 25px;
            overflow: hidden;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.05); 
            background: white;
        }
        .profil-details-card h3, .profil-form-card h3 {
            background-color: var(--hermes-bleu); 
            color: var(--hermes-or); 
            margin: 0;
            padding: 15px;
            font-size: 1.25em;
            font-weight: 700;
        }
        .profil-details-content, .profil-form-content {
            padding: 20px 30px; 
        }
        .profil-details-content p {
            margin: 10px 0;
        }
        .profil-details-content strong {
            min-width: 120px;
            display: inline-block;
            color: var(--texte-fonce);
        }
        .groupe-champ { margin-bottom: 20px; }
        .groupe-champ h4 { margin-top: 30px; color: #666; font-weight: 500;}
        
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
        
        .empty-state {
            padding: 30px;
            text-align: center;
            color: #777;
            font-style: italic;
        }
                /* ===========================================
           5. FENÊTRE MODALE (DÉTAILS COMMANDE)
           =========================================== */
        .modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.45);
            display: flex;
            justify-content: center;
            align-items: center;
            z-index: 999;
        }

        .modal-overlay.hidden {
            display: none;
        }

        .modal-content {
            background: #ffffff;
            border-radius: 12px;
            padding: 20px 24px 24px;
            width: 90%;
            max-width: 750px;
            max-height: 80vh;
            overflow-y: auto;
            box-shadow: var(--ombre-douce);
            position: relative;
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
            border-bottom: 1px solid var(--gris-bordure);
            padding-bottom: 8px;
        }

        .modal-header h2 {
            margin: 0;
            font-size: 1.3em;
            color: var(--hermes-bleu);
        }

        .modal-close-btn {
            background: transparent;
            border: none;
            font-size: 1.4em;
            cursor: pointer;
            color: #999;
        }

        .modal-close-btn:hover {
            color: #555;
        }

        .modal-body {
            font-size: 0.95em;
            color: var(--texte-fonce);
        }

    </style>
    
    <%@ page import="java.util.*, model.Produit, model.Commande, dao.ProduitDAO, dao.CommandeDAO" %>
<%
    // Produits
    ProduitDAO produitDAOADM = new ProduitDAO();
    List<Produit> produitsADM = produitDAOADM.getAllProduits();

    Map<String, Integer> stockParCategorieMap = new HashMap<>();
    for (Produit p : produitsADM) {
        stockParCategorieMap.put(
            p.getCategorie(),
            stockParCategorieMap.getOrDefault(p.getCategorie(), 0) + p.getStock()
        );
    }

    String[] couleursArray = {"#0A3962", "#FFC400", "#FF6B6B", "#4ECDC4", "#FF9F1C"};

    // Commandes
    CommandeDAO commandeDAOADM = new CommandeDAO();
    List<Commande> toutesLesCommandesADM = commandeDAOADM.getAllCommandes();

    int nbCommandesEnAttenteADM = 0;
    int nbCommandesValideesADM = 0;
    for (Commande c : toutesLesCommandesADM) {
        if ("En attente".equals(c.getStatutCommande())) nbCommandesEnAttenteADM++;
        else if ("Validée".equals(c.getStatutCommande())) nbCommandesValideesADM++;
    }
%>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
document.addEventListener('DOMContentLoaded', () => {
    // --- Chart Stock ---
    const ctxStock = document.getElementById('stockChart').getContext('2d');
    const stockChart = new Chart(ctxStock, {
        type: 'bar',
        data: {
            labels: [
                <% int i = 0; for (String cat : stockParCategorieMap.keySet()) { %>
                    "<%= cat %>"<%= (++i < stockParCategorieMap.size() ? "," : "") %>
                <% } %>
            ],
            datasets: [{
                label: 'Stock total',
                data: [
                    <% i = 0; for (Integer stock : stockParCategorieMap.values()) { %>
                        <%= stock %><%= (++i < stockParCategorieMap.size() ? "," : "") %>
                    <% } %>
                ],
                backgroundColor: [
                    <% for (i = 0; i < stockParCategorieMap.size(); i++) { %>
                        "<%= couleursArray[i % couleursArray.length] %>"<%= (i < stockParCategorieMap.size()-1 ? "," : "") %>
                    <% } %>
                ]
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: { position: 'top' },
                title: { display: true, text: 'Stock par catégorie' }
            }
        }
    });

    // --- Chart Commandes ---
    const ctxCommande = document.getElementById('commandeChart').getContext('2d');
    const commandeChart = new Chart(ctxCommande, {
        type: 'doughnut',
        data: {
            labels: ['En attente', 'Validée'],
            datasets: [{
                label: 'Commandes',
                data: [<%= nbCommandesEnAttenteADM %>, <%= nbCommandesValideesADM %>],
                backgroundColor: ['#FF6B6B', '#4ECDC4']
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: { position: 'top' },
                title: { display: true, text: 'Commandes par statut' }
            }
        }
    });
});
</script>

    <script>
        // Changement de section: Gère maintenant 7 sections
        function afficherSection(section) {
            // Liste des 7 sections à masquer par défaut
            ["produitSection", "commandeSection", "clientSection", 
             "AnalyticsSection", "DashboardSection", "enregistrerAdminSection", "mesInfosSection"].forEach(id => {
                const elem = document.getElementById(id);
                if (elem) elem.classList.add("hidden");
            });
            
            const target = document.getElementById(section);
            if (target) target.classList.remove("hidden");
            
            // Met à jour l'onglet actif dans la sidebar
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
            const rows = document.querySelectorAll("#" + tableId + " tbody tr");
            
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(filter) ? "" : "none";
            });
        }
        
        // Gestion de l'état initial et du sous-menu Settings
        document.addEventListener('DOMContentLoaded', () => {
            const settingsBtn = document.querySelector('.settings-btn');
            const submenu = document.querySelector('.submenu');
            const produitSection = document.getElementById("produitSection");
            
            // Masque toutes les sections sauf la section "Produits" (active par défaut)
            document.getElementById("commandeSection").classList.add("hidden");
            document.getElementById("clientSection").classList.add("hidden");
            document.getElementById("AnalyticsSection").classList.add("hidden");
            document.getElementById("DashboardSection").classList.add("hidden");
            document.getElementById("enregistrerAdminSection").classList.add("hidden");
            // NOTE: mesInfosSection sera gérée par l'action du lien
            
            if (produitSection) produitSection.classList.remove("hidden");

            // Gestion du sous-menu Settings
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
<script>
    // Fenêtre modale AJAX pour les détails de commande
    function showLignesCommande(idCommande) {
        const modal = document.getElementById('detailsModal');
        const body  = document.getElementById('detailsModalBody');

        modal.classList.remove('hidden');
        body.innerHTML = "<p>Chargement des détails...</p>";

        fetch('detailsCommande?idCommande=' + encodeURIComponent(idCommande), {
            headers: {
                'X-Requested-With': 'XMLHttpRequest'
            }
        })
        .then(response => {
            return response.text().then(text => {
                if (!response.ok) {
                    throw new Error("HTTP " + response.status + " - " + text);
                }
                return text;
            });
        })
        .then(html => {
            body.innerHTML = html;
        })
        .catch(error => {
            console.error(error);
            body.innerHTML =
                "<p style='color:red; white-space:pre-wrap;'>Erreur lors du chargement des détails :\n\n"
                + error.message + "</p>";
        });
    }

    function closeDetailsModal() {
        const modal = document.getElementById('detailsModal');
        modal.classList.add('hidden');
    }
</script>

<script>
    // filtrer commande
function filterCommande(inputId, tableId) {
    let filter = document.getElementById(inputId).value.toLowerCase();
    let rows   = document.querySelectorAll("#" + tableId + " tr");

    rows.forEach(row => {
        let idCommande  = row.cells[0]?.innerText.toLowerCase();   // colonne ID
        let dateCommande = row.cells[2]?.innerText.toLowerCase();  // colonne DATE

        // Si ID ou DATE contient le texte recherché → afficher
        if (idCommande.includes(filter) || dateCommande.includes(filter)) {
            row.style.display = "";
        } else {
            row.style.display = "none";
        }
    });
}
</script>
<script>
    // 🔍 Filtrer les clients (ID, prénom, nom, email, téléphone...)
    function filterClients() {
        const input = document.getElementById("searchClient");
        const filtre = input.value.toLowerCase().trim();

        const rows = document.querySelectorAll("#clientTable tr");

        rows.forEach(row => {
            const texteLigne = row.textContent.toLowerCase();

            if (filtre === "" || texteLigne.includes(filtre)) {
                row.style.display = "";
            } else {
                row.style.display = "none";
            }
        });
    }
</script>



<%@ page import="java.sql.*, dao.DBConnection" %>
<%
    // =============================
    // STATS DASHBOARD CALCULÉES ICI
    // =============================
    String queryProduits = "SELECT COUNT(*) AS totalProduits FROM produit";
    String queryCommandesAttente = "SELECT COUNT(*) AS totalAttente FROM commande WHERE statutCommande = 'En attente'";
    String queryCommandesValidees = "SELECT COUNT(*) AS totalValidees FROM commande WHERE statutCommande = 'Validée'";
    String queryVentesJour = "SELECT IFNULL(SUM(montantTotal), 0) AS totalJour FROM commande WHERE DATE(dateCommande) = CURDATE()";
    String queryVentesSemaine = "SELECT IFNULL(SUM(montantTotal), 0) AS totalSemaine FROM commande WHERE YEARWEEK(dateCommande, 1) = YEARWEEK(CURDATE(), 1)";
    String queryTotalGlobal = "SELECT IFNULL(SUM(montantTotal), 0) AS totalGlobal FROM commande";

    int totalProduits = 0;
    int totalAttente = 0;
    int totalValidees = 0;
    double totalJour = 0.0;
    double totalSemaine = 0.0;
    double totalGlobal = 0.0;

    try (Connection conn = DBConnection.getConnection();
         Statement stmt = conn.createStatement()) {

        ResultSet rs = stmt.executeQuery(queryProduits);
        if (rs.next()) totalProduits = rs.getInt("totalProduits");

        rs = stmt.executeQuery(queryCommandesAttente);
        if (rs.next()) totalAttente = rs.getInt("totalAttente");

        rs = stmt.executeQuery(queryCommandesValidees);
        if (rs.next()) totalValidees = rs.getInt("totalValidees");

        rs = stmt.executeQuery(queryVentesJour);
        if (rs.next()) totalJour = rs.getDouble("totalJour");

        rs = stmt.executeQuery(queryVentesSemaine);
        if (rs.next()) totalSemaine = rs.getDouble("totalSemaine");

        rs = stmt.executeQuery(queryTotalGlobal);
        if (rs.next()) totalGlobal = rs.getDouble("totalGlobal");

    } catch (SQLException e) {
        e.printStackTrace();
    }

    // On pose les attributs pour EL (${...}) que tu utilises déjà
    request.setAttribute("totalProduits", totalProduits);
    request.setAttribute("totalAttente", totalAttente);
    request.setAttribute("totalValidees", totalValidees);
    request.setAttribute("totalJour", totalJour);
    request.setAttribute("totalSemaine", totalSemaine);
    request.setAttribute("totalGlobal", totalGlobal);
%>


</head>

<body>
    <div class="dashboard-container">
        <aside class="sidebar">
            <div class="user-info-mini">
                <i class="fa-solid fa-user-circle"></i>
                <% if (admin != null) { %>
                    <h4>Bonjour, <%= admin.getNom() %></h4> <%-- ⬅️ AFFICHAGE ADMIN --%>
                <% } else { %>
                    <h4>Tableau de Bord Admin</h4>
                <% } %>
            </div>
              <nav class="main-nav">
                <ul>
                <li><a href="#dashboard" onclick="afficherSection('DashboardSection')"><span class="icon">🏠</span> Dashboard</a></li>
                
                <li><a href="#" onclick="afficherSection('AnalyticsSection')"><span class="icon">📊</span> Analytics</a></li>
                
                <li><a href="#" onclick="afficherSection('commandeSection')"><span class="icon">🛒</span> Commandes</a></li>
                
                <li class="active"><a href="#" onclick="afficherSection('produitSection')"><span class="icon">📦</span> Produits</a></li>
                
                <li><a href="#"  onclick="afficherSection('clientSection')"><span class="icon">👥</span> Clients</a></li>
                
                 <li class="settings-item">
                    <a href="#" class="settings-btn"><span class="icon">⚙️</span> Settings</a>
                    <ul class="submenu">
                        <a href="clientdashboard.jsp"><i class="fa-solid fa-arrow-left"></i> Retour aux achats</a>
                        <li><a href="#" onclick="afficherSection('enregistrerAdminSection')">Enregistrer un administrateur</a></li>
                        <li><a href="#" onclick="afficherSection('mesInfosSection')">Voir mes infos personnelles</a></li>
                             <li class="deconnexion">
                    <a href="deconnexion">
                        <i class="fa-solid fa-sign-out-alt"></i> <span>Déconnexion</span>
                    </a>
                </li>
            </ul>
        </nav>
       
        </aside>

        <main class="main-content">
            
         <div id="DashboardSection" class="card">
    <h1>Tableau de Bord Principal</h1>
    <div class="dashboard-stats">
        <p>🛍️ Produits disponibles : ${totalProduits}</p>
        <p>📦 Commandes en attente : ${totalAttente}</p>
        <p>✅ Commandes validées : ${totalValidees}</p>
        <p>💰 Ventes du jour : ${totalJour} $</p>
        <p>💵 Ventes de la semaine : ${totalSemaine} $</p>
        <p>🌐 Total global des ventes : ${totalGlobal} $</p>
    </div>
</div>
            
            

            
  <div id="AnalyticsSection" class="card">
    <h1>Analytics & Rapports</h1>

    <!-- Stocks par catégorie -->
    <h2>Stocks par catégorie</h2>
    <canvas id="stockChart" width="400" height="200"></canvas>

    <!-- Commandes par statut -->
    <h2>Commandes par statut</h2>
    <canvas id="commandeChart" width="400" height="200"></canvas>
</div>
            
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
                            <tr><td colspan="7" class="empty-state">Aucun produit trouvé.</td></tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>

<div id="commandeSection" class="card hidden">
    <%
        // 1. Initialisation et récupération de toutes les commandes
        CommandeDAO commandeDAO = new CommandeDAO();
        List<Commande> toutesLesCommandes = commandeDAO.getAllCommandes();

        // 2. Filtration des listes
        List<Commande> commandesEnAttente = new ArrayList<>();
        List<Commande> commandesValidees = new ArrayList<>();

        for (Commande c : toutesLesCommandes) {
            if ("En attente".equals(c.getStatutCommande())) {
                commandesEnAttente.add(c);
            } else if ("Validée".equals(c.getStatutCommande())) {
                commandesValidees.add(c);
            }
        }
    %>
    <header class="header">
        <h1>Gestion des Commandes</h1>
     <div class="actions">
    <input type="text"
           id="searchCommande"
           placeholder="🔍 ID commande ou date (ex: 2025-11-14)"
           onkeyup="
               filterCommande('searchCommande','commandeTableEnAttente');
               filterCommande('searchCommande','commandeTableValidee');
           ">
</div>


    </header>

    <h2 class="section-title"><i class="fa-solid fa-hourglass-half"></i> Commandes En Attente (<%= commandesEnAttente.size() %>)</h2>
    
    <% if (commandesEnAttente.isEmpty()) { %>
        <p class="empty-message">Aucune commande n'est actuellement en attente.</p>
    <% } else { %>
        <table class="commande-table">
            <thead>
                <tr>
                    <th>ID</th><th>Client (ID)</th><th>Date</th><th>Total (€)</th><th>Mode</th><th>Statut</th> <th>Actions</th>
                </tr>
            </thead>
            <tbody id="commandeTableEnAttente">
                <% for (Commande c : commandesEnAttente) { %>
                <tr>
                    <td><%= c.getIdCommande() %></td>
                    <td><%= c.getIdClient() %></td>
                    <td><%= c.getDateCommande() %></td>
                    <td><%= c.getMontantTotal() %></td>
                    <td><%= c.getModePaiement() %></td>
                    <td class="statut-cell"><strong><%= c.getStatutCommande() %></strong></td>
                    <td class="action-cell">
                        <form action="UpdateCommandeServlet" method="post" style="display:inline;">
                            <input type="hidden" name="idCommande" value="<%= c.getIdCommande() %>">
                            <input type="hidden" name="nouveauStatut" value="Validée">
                            <button type="submit" class="btn-valider">
                                <i class="fa-solid fa-check"></i> Valider
                            </button>
                        </form>
                        
                        <button onclick="showLignesCommande(<%= c.getIdCommande() %>)" class="btn-details">
                            <i class="fa-solid fa-list"></i> Détails
                        </button>
                            
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>

    <hr>

    <h2 class="section-title"><i class="fa-solid fa-check-circle"></i> Commandes Validées (<%= commandesValidees.size() %>)</h2>
    
    <% if (commandesValidees.isEmpty()) { %>
        <p class="empty-message">Aucune commande n'a été validée pour l'instant.</p>
    <% } else { %>
        <table class="commande-table">
            <thead>
                <tr>
                    <th>ID</th><th>Client (ID)</th><th>Date</th><th>Total (€)</th><th>Mode</th><th>Statut</th> <th>Actions</th>
                </tr>
            </thead>
            <tbody id="commandeTableValidee">
                <% for (Commande c : commandesValidees) { %>
                <tr>
                    <td><%= c.getIdCommande() %></td>
                    <td><%= c.getIdClient() %></td>
                    <td><%= c.getDateCommande() %></td>
                    <td><%= c.getMontantTotal() %></td>
                    <td><%= c.getModePaiement() %></td>
                    <td class="statut-cell"><span class="statut-valide">Validée</span></td>
                    <td class="action-cell">
                        <button onclick="showLignesCommande(<%= c.getIdCommande() %>)" class="btn-details">
                            <i class="fa-solid fa-list"></i> Détails
                        </button>
                        </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>
    
</div>
            
            <div id="clientSection" class="card hidden">
                <%
                    ClientDAO clientDAO = new ClientDAO();
                    List<Client> clients = clientDAO.getAll();
                %>
                <header class="header">
                    <h1>Liste des Clients</h1>
                   <div class="actions">
    <input type="text"
           id="searchClient"
           placeholder="🔍 Rechercher un client..."
           onkeyup="filterClients()">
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
            
    <div id="enregistrerAdminSection" class="card hidden">
    <h1>Enregistrer un nouvel Administrateur</h1>

    

    <div style="max-width: 400px; margin: 30px auto;">
        <h2>Formulaire Admin</h2>
        <form action="${pageContext.request.contextPath}/adminInscription" method="post">
            <div class="groupe-champ">
                <label>Nom complet :</label>
                <input type="text" name="nom" placeholder="Nom complet" required>
            </div>

            <div class="groupe-champ">
                <label>Email :</label>
                <input type="email" name="email" placeholder="exemple@mail.com" required>
            </div>

            <div class="groupe-champ">
                <label>Mot de passe :</label>
                <input type="password" name="motDePasse" placeholder="Mot de passe" required>
            </div>

            <div class="groupe-champ">
                <label>Confirmer le mot de passe :</label>
                <input type="password" name="confirmation" placeholder="Confirmation du mot de passe" required>
            </div>

            <div class="groupe-champ" style="text-align:center; margin-top:15px;">
                <button type="submit" class="btn">💾 Enregistrer l'Admin</button>
            </div>
        </form>
    </div>
</div>

            
            <div id="mesInfosSection" class="card hidden">
                 <%-- AFFICHAGE DES MESSAGES PROVENANT DE AdminProfilServlet --%>
                <% if (success != null || error != null) { %>
                    <div id="adminMessages">
                        <% if (success != null) { %>
                            <div class="success-msg"><i class="fa-solid fa-check-circle"></i> <%= success %></div>
                        <% } else if (error != null) { %>
                            <div class="error-msg"><i class="fa-solid fa-times-circle"></i> <%= error %></div>
                        <% } %>
                    </div>
                <% } %>
                
                <div class="profil-details-card">
                    <h3>Informations Administrateur</h3>
                    <div class="profil-details-content">
                         <p><strong>Nom :</strong> <%= admin.getNom() %></p>
                         <p><strong>Prénom :</strong> <%= admin.getNom() %></p>
                         <p><strong>Email :</strong> <%= admin.getEmail() %></p>
                    </div>
                </div>
                
                <hr>

                <div class="profil-form-card">
                    <h3>Modifier mes informations / Mot de passe</h3>
                    <div class="profil-form-content">
                        <form action="AdminProfilServlet" method="post"> 
                            <div class="groupe-champ">
                                <label for="adminEmail">Nouvel email :</label>
                                <input type="email" id="adminEmail" name="email" 
                                    value="<%= admin.getEmail() %>" required>
                            </div>

                            <h4>Changer le mot de passe</h4>
                            <div class="groupe-champ">
                                <label for="adminAncienMotDePasse">Ancien mot de passe :</label>
                                <input type="password" id="adminAncienMotDePasse" name="ancienMotDePasse">
                            </div>

                            <div class="groupe-champ">
                                <label for="adminNouveauMotDePasse">Nouveau mot de passe :</label>
                                <input type="password" id="adminNouveauMotDePasse" name="nouveauMotDePasse">
                            </div>

                            <div class="groupe-champ">
                                <label for="adminConfirmation">Confirmer le nouveau mot de passe :</label>
                                <input type="password" id="adminConfirmation" name="confirmation">
                            </div>

                            <button type="submit" class="btn">
                                <i class="fa-solid fa-save"></i> Mettre à jour le Profil Admin
                            </button>
                        </form>
                    </div>
                </div>
            </div>
                            
                             
<!-- Fenêtre modale pour les détails de commande -->
<div id="detailsModal" class="modal-overlay hidden">
    <div class="modal-content">
        <div class="modal-header">
            <h2>Détails de la commande</h2>
            <button class="modal-close-btn" onclick="closeDetailsModal()">&times;</button>
        </div>
        <div id="detailsModalBody" class="modal-body">
            <p>Chargement des détails...</p>
        </div>
    </div>
</div>

     
                            

        </main>
    </div>
</body>
</html>
