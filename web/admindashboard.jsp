<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, model.Client, model.Produit, model.Commande, dao.ClientDAO, dao.ProduitDAO, dao.CommandeDAO" %>

<%
    ClientDAO clientDAO = new ClientDAO();
    ProduitDAO produitDAO = new ProduitDAO();
    CommandeDAO commandeDAO = new CommandeDAO();

    List<Client> clients = clientDAO.getAll();
    List<Produit> produits = produitDAO.getAllProduits();
    List<Commande> commandes = commandeDAO.getAllCommandes();
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="admin.css">
</head>
<body>
<div class="dashboard-container">
<!-- ========================= SECTION CLIENT ========================== -->

    <section class="dashboard-section">
        <h2>👤 Gestion des Clients</h2>
        <table>
            <thead>
                <tr>
                    <th>ID</th><th>Nom</th><th>Email</th><th>Téléphone</th><th>Action</th>
                </tr>
            </thead>
            <tbody>
            <%
                for (Client c : clients) {
            %>
                <tr>
                    <td><%= c.getIdClient() %></td>
                    <td><%= c.getNom() + " " + c.getPrenom() %></td>
                    <td><%= c.getEmail() %></td>
                    <td><%= c.getTelephone() %></td>
                    <td>
                        <a href="ClientServlet?action=supprimer&id=<%= c.getIdClient() %>" class="btn-delete">🗑 Supprimer</a>
                    </td>
                </tr>
            <%
                }
            %>
            </tbody>
        </table>
    </section>


    <!-- =========================
         SECTION PRODUITS
    ========================== -->
   <section class="dashboard-section">
    <h2>📦 Gestion des Produits</h2>

    <form action="ProduitServlet" method="post" class="add-form">
        <input type="hidden" name="action" value="ajouter">
        <input type="text" name="nom" placeholder="Nom du produit" required>
        <input type="text" name="categorie" placeholder="Catégorie" required>
        <input type="text" name="description" placeholder="Description" required>
        <input type="number" name="prix" step="0.01" placeholder="Prix" required>
        <input type="number" name="stock" placeholder="Stock" required>
        <input type="text" name="urlImage" placeholder="URL de l'image">
        <button type="submit" class="btn-add">➕ Ajouter</button>
    </form>

    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Nom</th>
                <th>Catégorie</th>
                <th>Prix</th>
                <th>Stock</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
        <%
            for (Produit p : produits) {
        %>
            <tr>
                <td><%= p.getIdProduit() %></td>
                <td><%= p.getNom() %></td>
                <td><%= p.getCategorie() %></td>
                <td>HTG: <%= p.getPrix() %></td>
                <td><%= p.getStock() %></td>
                <td>
                    <a href="ProduitServlet?action=supprimer&id=<%= p.getIdProduit() %>" 
                       class="btn-delete" 
                       onclick="return confirm('Supprimer ce produit ?')">🗑 Supprimer</a>
                </td>
            </tr>
        <%
            }
        %>
        </tbody>
    </table>
</section>


    <!-- =========================
         SECTION VENTES / COMMANDES
    ========================== -->
    <section class="dashboard-section">
        <h2>💰 Gestion des Ventes</h2>
        <table>
            <thead>
                <tr>
                    <th>ID</th><th>Client</th><th>Montant</th><th>Date</th><th>Action</th>
                </tr>
            </thead>
            <tbody>
            <%
                for (Commande cmd : commandes) {
            %>
                <tr>
                    <td><%= cmd.getIdCommande() %></td>
                    <td>$<%= cmd.getMontantTotal() %></td>
                    <td><%= cmd.getDateCommande() %></td>
                    <td>
                        <a href="CommandeServlet?action=voir&id=<%= cmd.getIdCommande() %>" class="btn-view">👁 Voir</a>
                        <a href="CommandeServlet?action=supprimer&id=<%= cmd.getIdCommande() %>" class="btn-delete">🗑 Supprimer</a>
                    </td>
                </tr>
            <%
                }
            %>
            </tbody>
        </table>
    </section>

</div>

</body>
</html>
