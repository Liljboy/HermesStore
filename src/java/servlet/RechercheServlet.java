package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.ProduitDAO;
import model.Produit;

import java.io.IOException;
import java.util.List;

@WebServlet("/recherche")
public class RechercheServlet extends HttpServlet {

    private ProduitDAO produitDAO = new ProduitDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String categorie = request.getParameter("categorie_recherche");
        String terme = request.getParameter("terme_recherche");

        if (categorie == null || categorie.isEmpty()) {
            categorie = "all";
        }

        if (terme == null) {
            terme = "";
        }

        List<Produit> produits;

        // Si catégorie = "all" et terme vide, on affiche tous les produits
        if ("all".equalsIgnoreCase(categorie) && terme.isEmpty()) {
            produits = produitDAO.getAllProduits();
        } else {
            produits = produitDAO.rechercherProduits(categorie, terme);
        }

        // On met la liste des produits en attribut
        request.setAttribute("produits", produits);
        request.setAttribute("categorieSelectionnee", categorie);
        request.setAttribute("termeRecherche", terme);

        // On renvoie vers clientdashboard.jsp
        request.getRequestDispatcher("clientdashboard.jsp").forward(request, response);
        
    }
}
