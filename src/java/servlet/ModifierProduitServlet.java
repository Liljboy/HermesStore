package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Produit;
import dao.ProduitDAO;
import jakarta.servlet.RequestDispatcher;

import java.io.IOException;
@WebServlet("/modifierProduit")
public class ModifierProduitServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        ProduitDAO dao = new ProduitDAO();
        Produit produit = dao.getProduitById(id);
        request.setAttribute("produit", produit);
        RequestDispatcher dispatcher = request.getRequestDispatcher("modifierProduit.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        String nom = request.getParameter("nom");
        String categorie = request.getParameter("categorie");
        String description = request.getParameter("description");
        double prix = Double.parseDouble(request.getParameter("prix"));
        int stock = Integer.parseInt(request.getParameter("stock"));
        String urlImage = request.getParameter("urlImage");

        Produit produit = new Produit();
        produit.setIdProduit(id);
        produit.setNom(nom);
        produit.setCategorie(categorie);
        produit.setDescription(description);
        produit.setPrix(prix);
        produit.setStock(stock);
        produit.setUrlImage(urlImage);

        ProduitDAO dao = new ProduitDAO();
        dao.modifierProduit(produit);

        response.sendRedirect("produits");
    }
}
