package dao;

import model.Produit;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProduitDAO {

    // ==========================================================
    // 🔹 Méthode pour récupérer le nombre total de produits
    // ==========================================================
    public static int getTotalProduits() {
        int total = 0;
        String sql = "SELECT COUNT(*) FROM produit";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt(1);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return total;
    }

    // ==========================================================
    // 🔹 Connexion à la base
    // ==========================================================
    private Connection getConnection() throws SQLException {
        return DBConnection.getConnection(); 
    }

    // ==========================================================
    // 🔹 CRUD de Base
    // ==========================================================

    public boolean ajouterProduit(Produit produit) {
        String sql = "INSERT INTO produit (nom, categorie, description, prix, stock, urlImage) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, produit.getNom());
            ps.setString(2, produit.getCategorie());
            ps.setString(3, produit.getDescription());
            ps.setDouble(4, produit.getPrix());
            ps.setInt(5, produit.getStock());
            ps.setString(6, produit.getUrlImage());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean modifierProduit(Produit produit) {
        String sql = "UPDATE produit SET nom=?, categorie=?, description=?, prix=?, stock=?, urlImage=? WHERE idProduit=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, produit.getNom());
            ps.setString(2, produit.getCategorie());
            ps.setString(3, produit.getDescription());
            ps.setDouble(4, produit.getPrix());
            ps.setInt(5, produit.getStock());
            ps.setString(6, produit.getUrlImage());
            ps.setInt(7, produit.getIdProduit());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean supprimerProduit(int idProduit) {
        String sql = "DELETE FROM produit WHERE idProduit=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idProduit);
            return ps.executeUpdate() > 0; 

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================================
    // 🔹 Requêtes de Récupération
    // ==========================================================

    public List<Produit> getAllProduits() {
        List<Produit> produits = new ArrayList<>();
        String sql = "SELECT * FROM produit ORDER BY dateCreation DESC";
        try (Connection con = getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {

            while (rs.next()) {
                Produit p = new Produit();
                p.setIdProduit(rs.getInt("idProduit"));
                p.setNom(rs.getString("nom"));
                p.setCategorie(rs.getString("categorie"));
                p.setDescription(rs.getString("description"));
                p.setPrix(rs.getDouble("prix"));
                p.setStock(rs.getInt("stock"));
                p.setUrlImage(rs.getString("urlImage"));
                produits.add(p);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return produits;
    }

    public Produit getProduitById(int idProduit) {
        String sql = "SELECT * FROM produit WHERE idProduit=?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idProduit);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Produit p = new Produit();
                p.setIdProduit(rs.getInt("idProduit"));
                p.setNom(rs.getString("nom"));
                p.setCategorie(rs.getString("categorie"));
                p.setDescription(rs.getString("description"));
                p.setPrix(rs.getDouble("prix"));
                p.setStock(rs.getInt("stock"));
                p.setUrlImage(rs.getString("urlImage"));
                return p;
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Produit> getProduitsParCategorie(String categorie) {
        List<Produit> produits = new ArrayList<>();
        String sql = "SELECT * FROM produit WHERE categorie = ? ORDER BY dateCreation DESC";
        
        try (Connection con = getConnection(); 
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, categorie);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Produit p = new Produit();
                    p.setIdProduit(rs.getInt("idProduit"));
                    p.setNom(rs.getString("nom"));
                    p.setCategorie(rs.getString("categorie"));
                    p.setDescription(rs.getString("description"));
                    p.setPrix(rs.getDouble("prix"));
                    p.setStock(rs.getInt("stock"));
                    p.setUrlImage(rs.getString("urlImage"));
                    produits.add(p);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace(); 
        }
        return produits;
    }

    public List<String> getCategories() {
        List<String> categories = new ArrayList<>();
        String sql = "SELECT DISTINCT categorie FROM produit ORDER BY categorie";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                categories.add(rs.getString("categorie"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categories;
    }

    public List<Produit> rechercherProduits(String categorie, String terme) {
        List<Produit> produits = new ArrayList<>();
        String sql;

        if ("all".equalsIgnoreCase(categorie)) {
            sql = "SELECT * FROM produit WHERE nom LIKE ? OR description LIKE ? ORDER BY dateCreation DESC";
        } else {
            sql = "SELECT * FROM produit WHERE (nom LIKE ? OR description LIKE ?) AND categorie=? ORDER BY dateCreation DESC";
        }

        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, "%" + terme + "%");
            ps.setString(2, "%" + terme + "%");

            if (!"all".equalsIgnoreCase(categorie)) {
                ps.setString(3, categorie);
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Produit p = new Produit();
                p.setIdProduit(rs.getInt("idProduit"));
                p.setNom(rs.getString("nom"));
                p.setCategorie(rs.getString("categorie"));
                p.setDescription(rs.getString("description"));
                p.setPrix(rs.getDouble("prix"));
                p.setStock(rs.getInt("stock"));
                p.setUrlImage(rs.getString("urlImage"));
                produits.add(p);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return produits;
    }
}
