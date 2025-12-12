package servlet;

import com.google.gson.JsonObject;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/initiate-payment")
public class MonCashInitServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Tes credentials SANDBOX (à mettre en config si tu préfères)
    private static final String CLIENT_ID     = "115c98eac1fe339e5ade88d01ef18720";
    private static final String CLIENT_SECRET = "smHHGmemIK9HZeECX8ZnRJWzq4mIhiy1bSY_KU29mxOKPjsYBzkZY9wnzBEdvEkO";

    // Passerelle officielle (ne pas ajouter d'autres params)
    private static final String GATEWAY = "https://sandbox.moncashbutton.digicelgroup.com/Moncash-middleware";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();

        // Ces deux valeurs sont mises par ta CommandeServlet juste avant le forward
        Object orderIdObj  = session.getAttribute("orderIdGenere");      // si tu veux stocker un ID custom
        Object montantObj  = session.getAttribute("montantTotalCache");  // double
        // Dans ton code fourni, tu stockes commande.getIdCommande() dans "orderIdGenere".
        // Si tu préfères, renomme dans CommandeServlet pour que ce soit clair.

        // Si jamais tu as gardé "orderIdGenere" = idCommande (int), convertissons :
        String orderId = (orderIdObj != null) ? String.valueOf(orderIdObj) : null;
        double amount  = (montantObj instanceof Number) ? ((Number) montantObj).doubleValue() : 0.0;

        if (orderId == null || amount <= 0) {
            session.setAttribute("message", "Paramètres MonCash manquants (orderId/montant).");
            resp.sendRedirect("commande.jsp");
            return;
        }

        try {
            MonCashClient client = new MonCashClient(CLIENT_ID, CLIENT_SECRET);

            String access = client.getAccessToken();
            String payTok = client.createPayment(access, orderId, amount);

            // IMPORTANT : MonCash n’accepte que ?token=...
            String redirectUrl = GATEWAY + "/Payment/Redirect?token=" + URLEncoder.encode(payTok, StandardCharsets.UTF_8);

            // On peut garder des infos en session pour la page de retour
            session.setAttribute("lastPayOrderId", orderId);
            session.setAttribute("lastPayAmount", amount);

            resp.sendRedirect(redirectUrl);
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("message", "Erreur MonCash : " + e.getMessage());
            resp.sendRedirect("commande.jsp");
        }
    }

    // Option : si tu veux aussi accepter un GET direct (utile pour tester)
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }
}
