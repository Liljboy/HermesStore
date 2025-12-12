package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.text.DecimalFormat;
import java.util.List;

import dao.CommandeDAO;
import dao.LigneCommandeDAO;
import model.Commande;
import model.LigneCommande;

@WebServlet("/detailsCommande")
public class detailsCommande extends HttpServlet {

    private CommandeDAO commandeDAO;
    private LigneCommandeDAO ligneCommandeDAO;
    private DecimalFormat df;

    @Override
    public void init() throws ServletException {
        // DAO comme dans ta page admin.jsp
        commandeDAO = new CommandeDAO();
        ligneCommandeDAO = new LigneCommandeDAO();
        df = new DecimalFormat("#,##0.00");
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html; charset=UTF-8");

        // 1) Récupération du paramètre
        String idStr = request.getParameter("idCommande");
        if (idStr == null || idStr.isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("idCommande manquant");
            return;
        }

        try {
            int idCommande = Integer.parseInt(idStr);

            // 2) Récupérer la commande
            Commande cmd = commandeDAO.getCommandeById(idCommande);

            if (cmd == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.getWriter().write("Commande introuvable");
                return;
            }

            // 3) Récupérer les lignes de cette commande
            // 👉 tu as déjà cette méthode dans LigneCommandeDAO :
            //     getLignesCommandeByCommandeId(int idCommande)
            List<LigneCommande> lignes =
                    ligneCommandeDAO.getLignesCommandeByCommandeId(idCommande);

            // 4) Poser les attributs pour ta JSP dans WEB-INF/admin
            request.setAttribute("commande", cmd);
            request.setAttribute("lignes", lignes);
            request.setAttribute("df", df);

            // 5) Forward vers la JSP de la fenêtre AJAX
            request.getRequestDispatcher("/WEB-INF/admin/detailsCommande.jsp")
                   .forward(request, response);

        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("idCommande invalide");
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("Erreur interne : " + e.getMessage());
        }
    }
}
