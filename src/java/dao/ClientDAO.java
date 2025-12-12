package dao;

import model.Client;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ClientDAO {

    public boolean insert(Client client) {
        String sql = "INSERT INTO client (prenom, nom, email, telephone, motDePasse) VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, client.getPrenom());
            ps.setString(2, client.getNom());
            ps.setString(3, client.getEmail());
            ps.setString(4, client.getTelephone());
            ps.setString(5, client.getMotDePasse());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }


    public List<Client> getAll() {
        List<Client> clients = new ArrayList<>();
        String sql = "SELECT * FROM client";

        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {

            while (rs.next()) {
                Client c = new Client(
                    rs.getInt("idClient"),
                    rs.getString("prenom"),
                    rs.getString("nom"),
                    rs.getString("email"),
                    rs.getString("telephone"),
                    rs.getString("motDePasse"),
                    rs.getTimestamp("dateInscription")
                );
                clients.add(c);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return clients;
    }

    // ✅ Récupérer un client par email
    public Client getByEmail(String email) {
        String sql = "SELECT * FROM client WHERE email = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return new Client(
                    rs.getInt("idClient"),
                    rs.getString("prenom"),
                    rs.getString("nom"),
                    rs.getString("email"),
                    rs.getString("telephone"),
                    rs.getString("motDePasse"),
                    rs.getTimestamp("dateInscription")
                );
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

 
    public boolean delete(int idClient) {
        String sql = "DELETE FROM client WHERE idClient = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idClient);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean update(Client client) {
    String sql = "UPDATE client SET email=?, motDePasse=? WHERE idClient=?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {
        ps.setString(1, client.getEmail());
        ps.setString(2, client.getMotDePasse());
        ps.setInt(3, client.getIdClient());
        return ps.executeUpdate() > 0;
    } catch (SQLException e) {
        e.printStackTrace();
        return false;
    }
}
    public boolean updateStatutCommande(int idCommande, String nouveauStatut) {
    String sql = "UPDATE commande SET statutCommande = ? WHERE idCommande = ?";
    try (Connection con = DBConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {

        pst.setString(1, nouveauStatut);
        pst.setInt(2, idCommande);

        int affectedRows = pst.executeUpdate();
        return affectedRows > 0;

    } catch (SQLException e) {
        e.printStackTrace();
        return false;
    }
}

}
