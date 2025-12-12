<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inscription - Hermes Store</title>
    <link rel="stylesheet" href="css/inscription.css"> 
</head>
<body>
    <div class="conteneur-principal">
        
        <!-- Colonne illustration -->
        <div class="colonne-illustration">
            <img src="images/xyz.png" alt="Rejoignez Hermes Store" class="illustration-principale">
            <div class="texte-illustration">
                <h3>Créez votre compte Hermes Store</h3> 
                <p>Profitez de paiements <span class="highlight-gold">sécurisés</span> et d’une expérience d’achat <span class="highlight-gold">simplifiée</span>. Inscrivez-vous en quelques étapes.</p>
            </div>
        </div>
        
        <!-- Colonne formulaire -->
        <div class="colonne-formulaire">
            <div class="conteneur-logo">
                <img src="images/H.png" alt="Logo Hermes Store" class="logo-hermes">
            </div>
            
            <h2>Créer un compte <br> et commencer à acheter !</h2>
            
            <!-- Formulaire -->
            <form action="${pageContext.request.contextPath}/inscription" method="post" class="formulaire-inscription">
                
                <div class="groupe-champ-ligne">
                    <div class="groupe-champ demi-largeur">
                        <input type="text" id="prenom" name="prenom" placeholder="Prénom" required>
                    </div>
                    <div class="groupe-champ demi-largeur">
                        <input type="text" id="nom" name="nom" placeholder="Nom" required>
                    </div>
                </div>

                <div class="groupe-champ-ligne">
                    <div class="groupe-champ demi-largeur">
                        <input type="email" id="email" name="email" placeholder="Adresse e-mail" required>
                    </div>
                    <div class="groupe-champ demi-largeur">
                        <input type="tel" id="telephone" name="telephone" placeholder="Numéro de téléphone">
                    </div>
                </div>
                
                <div class="groupe-champ">
                    <input type="password" id="motDePasse" name="motDePasse" placeholder="Mot de passe" required>
                </div>

                <div class="groupe-champ">
                    <input type="password" id="confirmation" name="confirmation" placeholder="Confirmer le mot de passe" required>
                </div>
                
                <div class="ligne-options accepter-conditions">
                    <label>
                        <input type="checkbox" name="acceptTerms" required> J'accepte les <a href="#" class="lien-conditions">conditions d'utilisation</a>
                    </label>
                </div>
                
                <button type="submit" class="btn-inscription">S'INSCRIRE</button>
            </form>
            
            <p class="texte-connexion">
                Déjà un compte ? <a href="connexion.jsp" class="lien-connexion">Se connecter</a>
            </p>
        </div>
    </div>
</body>
</html>
