<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Inscription Administrateur - Hermes Store</title>
    <link rel="stylesheet" href="style.css"> <!-- ton style existant -->
    <style>
        /* petites adaptations locales pour le formulaire admin */
        .form-admin { max-width: 480px; margin: 0 auto; }
        .form-admin h2 { text-align:center; color: var(--hermes-bleu); margin-bottom: 18px; }
        .small-info { font-size: 0.9em; color: var(--texte-moyen); text-align:center; margin-bottom: 12px; }
    </style>
</head>
<body>
<div class="conteneur-principal" style="max-width:900px; min-height:450px;">
    <div class="colonne-formulaire" style="flex:1; padding:40px;">
        <div class="conteneur-logo">
            <img src="images/H.png" alt="Logo" class="logo-hermes">
        </div>

        <div class="form-admin">
            <h2>Créer un compte administrateur</h2>

            <% String success = (String) request.getAttribute("success"); %>
            <% String error = (String) request.getAttribute("error"); %>

            <% if (success != null) { %>
                <div class="message-success" style="background:#e6ffed;border:1px solid #8fd19a;padding:10px;border-radius:8px;margin-bottom:12px;text-align:center;color:#19692b;"><%= success %></div>
            <% } %>

            <% if (error != null) { %>
                <div class="message-erreur"><%= error %></div>
            <% } %>

            <form action="${pageContext.request.contextPath}/adminInscription" method="post" novalidate>
                <div class="groupe-champ">
                    <input type="text" name="nom" placeholder="Nom complet" required>
                </div>

                <div class="groupe-champ">
                    <input type="email" name="email" placeholder="Email" required>
                </div>

                <div class="groupe-champ">
                    <input type="password" name="motDePasse" placeholder="Mot de passe" required>
                </div>

                <div class="groupe-champ">
                    <input type="password" name="confirmation" placeholder="Confirmer le mot de passe" required>
                </div>

                <div class="groupe-champ">
                    <button type="submit" class="btn-connexion">Créer l'administrateur</button>
                </div>
            </form>

            <p class="small-info">Après création, vous pouvez vous connecter via la page de connexion.</p>
        </div>
    </div>
</div>
</body>
</html>

