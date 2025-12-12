package dao;

import model.Administrateur;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdministrateurDAO {

    public Administrateur getByEmail(String email) {
        Administrateur admin = null;
        String sql = "SELECT * FROM administrateur WHERE email = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setString(1, email);
            ResultSet rs = pst.executeQuery();

            if (rs.next()) {
                admin = new Administrateur();
                admin.setId(rs.getInt("idAdmin"));           // <-- idAdmin ici
                admin.setNom(rs.getString("nom"));
                admin.setEmail(rs.getString("email"));
                admin.setMotDePasse(rs.getString("motDePasse"));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return admin;
    }

    public List<Administrateur> getAll() {
        List<Administrateur> admins = new ArrayList<>();
        String sql = "SELECT * FROM administrateur";

        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {

            while (rs.next()) {
                Administrateur admin = new Administrateur();
                admin.setId(rs.getInt("idAdmin"));         // <-- idAdmin ici
                admin.setNom(rs.getString("nom"));
                admin.setEmail(rs.getString("email"));
                admin.setMotDePasse(rs.getString("motDePasse"));
                admins.add(admin);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return admins;
    }

    public boolean insert(Administrateur admin) {
        String sql = "INSERT INTO administrateur(nom,email,motDePasse) VALUES (?,?,?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setString(1, admin.getNom());
            pst.setString(2, admin.getEmail());
            pst.setString(3, admin.getMotDePasse());
            int rows = pst.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return false;
    }
public boolean update(Administrateur admin) {
    String sql = "UPDATE administrateur SET email = ?, motDePasse = ? WHERE idAdmin = ?";
    
    try (Connection con = DBConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {
        
        pst.setString(1, admin.getEmail());
        pst.setString(2, admin.getMotDePasse());
        pst.setInt(3, admin.getId());
        
        int rows = pst.executeUpdate();
        return rows > 0; // true si au moins une ligne a été modifiée
        
    } catch (SQLException e) {
        e.printStackTrace();
        return false;
    }
}

}
