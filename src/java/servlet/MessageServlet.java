package servlet;

import dao.CommandeDAO;
import dao.LigneCommandeDAO;
import model.Commande;
import model.LigneCommande;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Nécessite MonCashClient pour l'appel API de vérification
// import servlet.MonCashClient;
// import com.google.gson.JsonObject;

@WebServlet("/message") // L'AlertUrl configurée dans MonCash
public class MessageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final CommandeDAO commandeDAO = new CommandeDAO();
    private final LigneCommandeDAO ligneCommandeDAO = new LigneCommandeDAO();

    // Credentials pour l'appel de vérification (RetrieveTransactionPayment)
    private static final String CLIENT_ID = "115c98eac1fe339e5ade88d01ef18720";
    private static final String CLIENT_SECRET = "smHHGmemIK9HZeECX8ZnRJWzq4mIhiy1bSY_KU29mxOKPjsYBzkZY9wnzBEdvEkO";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Récupération des paramètres MonCash envoyés à l'AlertUrl
        String moncashStatus = request.getParameter("status");
        String moncashTransactionId = request.getParameter("transactionId");
        String moncashOrderId = request.getParameter("orderId"); // L'UUID généré par CommandeServlet

        HttpSession session = request.getSession(false);

        // 2. Vérification de base : session valide, statut SUCCESS, orderId présent
        if (session == null || moncashOrderId == null || !"SUCCESS".equalsIgnoreCase(moncashStatus)) {
            response.sendRedirect("paiement-echec.jsp");
            return;
        }

        // 3. Récupération des données de la commande stockées en session par CommandeServlet
        Integer idClient = (Integer) session.getAttribute("client_id");
        Double montantTotal = (Double) session.getAttribute("montantTotalCache");
        String adresseLivraison = (String) session.getAttribute("adresse_livraison");
        String modePaiement = (String) session.getAttribute("mode_paiement");
        String expectedOrderId = (String) session.getAttribute("orderIdGenere");

        @SuppressWarnings("unchecked")
        List<LigneCommande> lignes = (List<LigneCommande>) session.getAttribute("lignes_a_inserer");

        // 4. Vérifications de cohérence
        if (idClient == null ||
            montantTotal == null ||
            lignes == null ||
            expectedOrderId == null ||
            !moncashOrderId.equals(expectedOrderId)) {

            // Incohérence entre la réponse MonCash et les données session
            response.sendRedirect("paiement-echec.jsp");
            return;
        }

        try {
            // 5. VÉRIFICATION CRITIQUE : appel API MonCash (RetrieveTransactionPayment)
            boolean transactionValide = false;

            // TODO : Remplacer la simulation par l'appel réel à MonCashClient
            //
            // MonCashClient client = new MonCashClient(CLIENT_ID, CLIENT_SECRET);
            // JsonObject details = client.retrieveTransaction(moncashTransactionId);
            // transactionValide =
            //     "COMPLETED".equalsIgnoreCase(details.get("status").getAsString())
            //     && details.get("amount").getAsDouble() == montantTotal;

            // 🔁 Pour le moment : simulation d'une transaction valide
            transactionValide = true;

            if (!transactionValide) {
                response.sendRedirect("paiement-echec.jsp");
                return;
            }

            // ✅ 6. TRANSACTION MONCASH VALIDÉE → INSERTION IMMÉDIATE EN BASE

            // 6a. Création de l'objet Commande
            Commande commande = new Commande();
            commande.setIdClient(idClient);
            commande.setMontantTotal(montantTotal);
            commande.setAdresseLivraison(adresseLivraison);
            commande.setModePaiement(modePaiement); // doit être "MonCash"
            commande.setMoncashTransactionId(moncashTransactionId); // on stocke l'ID de transaction réel

            // 6b. Insertion de la commande en base
            int idCommandeGenere = commandeDAO.insererCommande(commande);

            if (idCommandeGenere == -1) {
                // problème lors de l'insertion
                response.sendRedirect("paiement-echec.jsp");
                return;
            }

            // 6c. Insertion des lignes de commande
            for (LigneCommande ligne : lignes) {
                ligne.setIdCommande(idCommandeGenere);
                ligneCommandeDAO.insererLigneCommande(ligne);
            }

            // 6d. Nettoyage de la session
            session.removeAttribute("panier");
            session.removeAttribute("client_id");
            session.removeAttribute("montantTotalCache");
            session.removeAttribute("orderIdGenere");
            session.removeAttribute("adresse_livraison");
            session.removeAttribute("mode_paiement");
            session.removeAttribute("lignes_a_inserer");

            // 6e. Message de succès
            session.setAttribute("commandeSucces", "true");
            session.setAttribute("messageConfirmation",
                    "Le paiement MonCash a été validé. Votre commande est enregistrée et en cours de traitement.");

            // 6f. Redirection vers la page de confirmation
            response.sendRedirect("message.jsp");
            return;

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("paiement-echec.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
