package servlet;

import dao.ProduitDAO;
import model.Produit;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/produits")
public class ProduitServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        ProduitDAO produitDAO = new ProduitDAO();
        List<Produit> produits = produitDAO.getAllProduits();

        // Envoie la liste à la page JSP
        request.setAttribute("produits", produits);

        // Redirige vers la page principale (celle avec la section PRODUITS)
        RequestDispatcher dispatcher = request.getRequestDispatcher("listeProduits.jsp");
        dispatcher.forward(request, response);
        
    }
}
