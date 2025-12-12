<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Connexion - Hermes Store</title>
    <link rel="stylesheet" href="css/connexion.css">
</head>
<body>

<div class="conteneur-principal">

    <!-- Colonne illustration (optionnel, peut être supprimé pour plus de discrétion) -->
    <div class="colonne-illustration">
        <img src="images/xyz.png" alt="Rejoignez Hermes Store" class="illustration-principale">
        <div class="texte-illustration">
            <h3>Connectez-vous à Hermes Store</h3>
            <p>Profitez de paiements <span class="highlight-gold">sécurisés</span> et d’une expérience d’achat <span class="highlight-gold">simplifiée</span>.</p>
        </div>
    </div>

    <!-- Colonne formulaire -->
    <div class="colonne-formulaire">
        <div class="conteneur-logo">
            <img src="images/H.png" alt="Logo Hermes Store" class="logo-hermes">
        </div>

        <h2>Se connecter</h2>

        <% String error = (String) request.getAttribute("error"); %>
        <% if(error != null) { %>
            <div class="message-erreur"><%= error %></div>
        <% } %>

        <form action="Connexion" method="post" class="formulaire-connexion">

            <div class="groupe-champ">
                <input type="email" name="email" placeholder="Email" required>
            </div>

            <div class="groupe-champ">
                <input type="password" name="motDePasse" placeholder="Mot de passe" required>
            </div>

            <!-- Sélecteur de rôle discret -->
            <div class="groupe-champ">
                <select name="role" class="role-discret">
                    <option value="client" selected>Client</option>
                    <option value="admin">Administrateur</option>
                </select>
            </div>

            <button type="submit" class="btn-connexion">Se connecter</button>

            <p class="texte-inscription">
                Pas encore de compte ? <a href="inscription.jsp" class="lien-inscription">Créer un compte</a>
            </p>
        </form>
    </div>

</div>

</body>
</html>
