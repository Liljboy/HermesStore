package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import dao.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/supprimerClient")
public class SupprimerClientServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            // Redirige vers la page produits si aucun ID n’est fourni
            response.sendRedirect("produits?section=clients&error=id_manquant");
            return;
        }

        int idClient;
        try {
            idClient = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            // Si l'ID n'est pas un nombre valide
            response.sendRedirect("produits?section=clients&error=id_invalide");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null) {
                String sql = "DELETE FROM client WHERE idClient = ?";
                try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                    stmt.setInt(1, idClient);
                    int rows = stmt.executeUpdate();

                    if (rows > 0) {
                        System.out.println("✅ Client supprimé avec succès !");
                        response.sendRedirect("produits?section=clients&success=suppression_ok");
                    } else {
                        System.out.println("⚠️ Aucun client trouvé avec cet ID.");
                        response.sendRedirect("produits?section=clients&error=client_introuvable");
                    }
                }
            } else {
                System.out.println("❌ Échec de la connexion à la base de données !");
                response.sendRedirect("produits?section=clients&error=connexion_DB");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("produits?section=clients&error=erreur_SQL");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
