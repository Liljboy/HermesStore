package servlet;

import dao.ProduitDAO;
import model.Produit;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ajouterProduit")
public class AjouterProduitServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private ProduitDAO produitDAO = new ProduitDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Récupération des champs du formulaire
        String nom = request.getParameter("nom");
        String categorie = request.getParameter("categorie");
        String description = request.getParameter("description");
        String prixStr = request.getParameter("prix");
        String stockStr = request.getParameter("stock");
        String urlImage = request.getParameter("urlImage");

        // Conversion des champs numériques
        double prix = 0;
        int stock = 0;
        try {
            prix = Double.parseDouble(prixStr);
        } catch (NumberFormatException e) {
            // éventuellement loguer l'erreur
        }

        try {
            stock = Integer.parseInt(stockStr);
        } catch (NumberFormatException e) {
            // éventuellement loguer l'erreur
        }

        // Création de l'objet produit
        Produit produit = new Produit();
        produit.setNom(nom);
        produit.setCategorie(categorie);
        produit.setDescription(description);
        produit.setPrix(prix);
        produit.setStock(stock);
        produit.setUrlImage(urlImage);

        // Appel DAO pour ajouter le produit
        boolean success = produitDAO.ajouterProduit(produit);

        // Stocker un message dans la session
        HttpSession session = request.getSession();
        if (success) {
            session.setAttribute("message", "✅ Produit ajouté avec succès !");
            session.setAttribute("messageType", "success");
        } else {
            session.setAttribute("message", "⚠️ Erreur lors de l'ajout du produit !");
            session.setAttribute("messageType", "error");
        }

        // Redirection vers la page de liste des produits
        response.sendRedirect("listeProduits.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Rediriger vers la liste des produits si quelqu’un tente d’accéder via GET
        response.sendRedirect("listeProduits.jsp");
    }
}
