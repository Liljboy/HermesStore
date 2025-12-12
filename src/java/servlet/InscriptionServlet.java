package servlet;

import dao.ClientDAO;
import model.Client;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/inscription")
public class InscriptionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String prenom = request.getParameter("prenom");
        String nom = request.getParameter("nom");
        String email = request.getParameter("email");
        String telephone = request.getParameter("telephone");
        String motDePasse = request.getParameter("motDePasse");
        String confirmation = request.getParameter("confirmation");
        
        if (!motDePasse.equals(confirmation)) {
            request.setAttribute("error", " Les mots de passe ne correspondent pas !");
            request.getRequestDispatcher("inscription.jsp").forward(request, response);
            return;
        }

        ClientDAO clientDAO = new ClientDAO();

        if (clientDAO.getByEmail(email) != null) {
            request.setAttribute("error", "Un compte existe déjà avec cet email !");
            request.getRequestDispatcher("inscription.jsp").forward(request, response);
            return;
        }

      
        String motDePasseHash = BCrypt.hashpw(motDePasse, BCrypt.gensalt());

        
        Client client = new Client(prenom, nom, email, telephone, motDePasseHash);

        boolean success = clientDAO.insert(client);

        if (success) {
            request.setAttribute("success", "Inscription réussie ! Vous pouvez maintenant vous connecter.");
            request.getRequestDispatcher("connexion.jsp").forward(request, response);
        } else {
            request.setAttribute("error", "Erreur lors de l’inscription. Veuillez réessayer.");
            request.getRequestDispatcher("inscription.jsp").forward(request, response);
        }
    }
}
