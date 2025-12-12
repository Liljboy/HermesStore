<%@ page import="dao.CommandeDAO,dao.LigneCommandeDAO" %>
<%@ page import="model.Commande,model.LigneCommande" %>
<%@ page import="java.util.List" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // ============================
    // 1. Protection double insertion
    // ============================
    Boolean commandeDejaInseree = (Boolean) session.getAttribute("commandeDejaInseree");
    if (Boolean.TRUE.equals(commandeDejaInseree)) {
        // On ne réinsère pas, on affiche juste le message plus bas
    } else {
        // ============================
        // 2. Récupération des données en session
        // ============================
        Integer idClient = (Integer) session.getAttribute("client_id");
        Double montantTotal = (Double) session.getAttribute("montantTotalCache");
        String adresseLivraison = (String) session.getAttribute("adresse_livraison");
        String modePaiement = (String) session.getAttribute("mode_paiement");

        @SuppressWarnings("unchecked")
        List<LigneCommande> lignes = (List<LigneCommande>) session.getAttribute("lignes_a_inserer");

        if (idClient == null || montantTotal == null || adresseLivraison == null
                || modePaiement == null || lignes == null || lignes.isEmpty()) {
            // Données manquantes => retour au dashboard
            response.sendRedirect("clientdashboard.jsp");
            return;
        }

        // Récupération éventuelle d'un transactionId MonCash (si renvoyé en paramètre)
        String moncashTransactionId = request.getParameter("transactionId");
        if (moncashTransactionId == null || moncashTransactionId.trim().isEmpty()) {
            // Si pas de transactionId, on laisse null pour les paiements CASH
            moncashTransactionId = null;
        }

        // ============================
        // 3. Insertion en base
        // ============================
        try {
            CommandeDAO commandeDAO = new CommandeDAO();
            LigneCommandeDAO ligneDAO = new LigneCommandeDAO();

            // Création de la commande
            Commande commande = new Commande();
            commande.setIdClient(idClient);
            commande.setMontantTotal(montantTotal);
            commande.setAdresseLivraison(adresseLivraison);
            commande.setModePaiement(modePaiement);
            commande.setMoncashTransactionId(moncashTransactionId); // null si CASH, rempli si MonCash

            int idCommandeGenere = commandeDAO.insererCommande(commande);

            if (idCommandeGenere == -1) {
                response.sendRedirect("paiement-echec.jsp");
                return;
            }

            // Insertion des lignes de commande
            for (LigneCommande lc : lignes) {
                lc.setIdCommande(idCommandeGenere);
                ligneDAO.insererLigneCommande(lc);
            }

            // Nettoyage des données temporaires
            session.removeAttribute("panier");
            session.removeAttribute("client_id");
            session.removeAttribute("adresse_livraison");
            session.removeAttribute("mode_paiement");
            session.removeAttribute("montantTotalCache");
            session.removeAttribute("lignes_a_inserer");
            session.removeAttribute("orderIdGenere");

            // Flag pour éviter une insertion double si on refresh message.jsp
            session.setAttribute("commandeDejaInseree", Boolean.TRUE);

            // Message de succès
            session.setAttribute("messageConfirmation",
                    "Votre commande a été enregistrée avec succès. Elle est en cours de traitement.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("paiement-echec.jsp");
            return;
        }
    }

    String messageConfirmation = (String) session.getAttribute("messageConfirmation");
    if (messageConfirmation == null || messageConfirmation.trim().isEmpty()) {
        messageConfirmation = "Votre commande a été enregistrée avec succès.";
    }
%>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Commande Confirmée - Hermès Store</title>

    <!-- Redirection auto vers le dashboard après 10s -->
    <meta http-equiv="refresh" content="10; url=clientdashboard.jsp"> 

    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <link rel="stylesheet" href="css/clientdashboard.css">
    
    <style>
        .message-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 80vh; 
            text-align: center;
            padding: 20px;
            font-family: "Roboto", sans-serif;
        }
        .success-icon {
            font-size: 5em;
            color: #008000;
            margin-bottom: 20px;
        }
        .message-title {
            color: #005691; 
            font-size: 2.5em;
            margin-bottom: 15px;
        }
        .message-text {
            color: #333;
            font-size: 1.2em;
            margin-bottom: 30px;
            max-width: 600px;
        }
        .btn-accueil {
            background-color: #005691; 
            color: white;
            padding: 12px 25px;
            border-radius: 5px;
            text-decoration: none;
            font-weight: 500;
            transition: background-color 0.3s;
        }
        .btn-accueil:hover {
            background-color: #00406c;
        }
        .timer-text {
            margin-top: 20px;
            font-size: 0.9em;
            color: #666;
        }
    </style>
</head>
<body>

<div class="message-container">
    <i class="fa-solid fa-circle-check success-icon"></i>
    <h1 class="message-title">Merci pour votre commande !</h1>
    
    <p class="message-text">
        <%= messageConfirmation %>
    </p>
    
    <a href="clientdashboard.jsp" class="btn-accueil">
        <i class="fa-solid fa-house"></i> Retour à l'accueil
    </a>
    
    <p class="timer-text">
        Redirection automatique vers l'accueil dans <span id="countdown">10</span> secondes...
    </p>
</div>

<script>
    // Script pour le compte à rebours dynamique
    let time = 10;
    const countdownElement = document.getElementById('countdown');

    function updateCountdown() {
        if (time > 0) {
            time--;
            countdownElement.textContent = time;
            setTimeout(updateCountdown, 1000); 
        }
    }

    updateCountdown();
</script>

</body>
</html>
