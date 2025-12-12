package dao;

import model.LigneCommande;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LigneCommandeDAO {

    // Nom de vos tables (à ajuster si différent, ici 'ligne_commande' et 'produit')
    private static final String TABLE_LIGNE_COMMANDE = "ligne_commande";
    private static final String TABLE_PRODUIT = "produit"; 

    // Méthode d'insertion (LAISSÉE INTACTE)
    public void insererLigneCommande(LigneCommande ligne) {
        String sql = "INSERT INTO " + TABLE_LIGNE_COMMANDE + " (idCommande, idProduit, quantite, prixUnitaireCommande) VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pst.setInt(1, ligne.getIdCommande());
            pst.setInt(2, ligne.getIdProduit());
            pst.setInt(3, ligne.getQuantite());
            pst.setDouble(4, ligne.getPrixUnitaireCommande());

            pst.executeUpdate();

            try (ResultSet generatedKeys = pst.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    ligne.setIdLigneCommande(generatedKeys.getInt(1));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // ==============================================================
    // 🚩 MISE À JOUR : Renommé et modifié pour inclure le Nom Produit
    // ==============================================================
    /**
     * Récupère toutes les lignes de commande pour une commande donnée,
     * en incluant le nom du produit via une jointure (JOIN) avec la table Produit.
     * * @param idCommande L'ID de la commande.
     * @return Une liste d'objets LigneCommande enrichis du nom du produit.
     */
    public List<LigneCommande> getLignesCommandeByCommandeId(int idCommande) {
        List<LigneCommande> lignes = new ArrayList<>();
        
        // Requête SQL avec une JOINTURE pour obtenir le nom du produit (p.nom)
        final String sql = "SELECT lc.idLigneCommande, lc.idCommande, lc.idProduit, lc.quantite, lc.prixUnitaireCommande, "
                         + "p.nom AS nomProduit " // Récupère le nom du produit avec l'alias nomProduit
                         + "FROM " + TABLE_LIGNE_COMMANDE + " lc "
                         + "INNER JOIN " + TABLE_PRODUIT + " p ON lc.idProduit = p.idProduit "
                         + "WHERE lc.idCommande = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setInt(1, idCommande);
            
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    LigneCommande ligne = new LigneCommande();
                    ligne.setIdLigneCommande(rs.getInt("idLigneCommande"));
                    ligne.setIdCommande(rs.getInt("idCommande"));
                    ligne.setIdProduit(rs.getInt("idProduit"));
                    ligne.setQuantite(rs.getInt("quantite"));
                    ligne.setPrixUnitaireCommande(rs.getDouble("prixUnitaireCommande"));
                    
                    // 🎯 Mapping du nom du produit récupéré par la JOIN
                    ligne.setNomProduit(rs.getString("nomProduit")); 
                    
                    lignes.add(ligne);
                }
            }

        } catch (SQLException e) {
            System.err.println("Erreur SQL lors de la récupération des lignes de commande: " + e.getMessage());
            e.printStackTrace();
        }

        return lignes;
    }

    public List<LigneCommande> getLignesParCommande1(int idCommande) {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }
    public List<LigneCommande> getLignesParCommande(int idCommande) {
    List<LigneCommande> lignes = new ArrayList<>();

    String sql =
        "SELECT lc.id_commande, lc.id_produit, lc.quantite, lc.prix_unitaire_commande, " +
        "       p.nom AS nom_produit " +
        "FROM ligne_commande lc " +
        "JOIN produit p ON lc.id_produit = p.id_produit " +
        "WHERE lc.id_commande = ?";

    try (Connection con = DBConnection.getConnection();
         PreparedStatement ps = con.prepareStatement(sql)) {

        ps.setInt(1, idCommande);

        try (ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                LigneCommande ligne = new LigneCommande();
                ligne.setIdCommande(rs.getInt("id_commande"));
                ligne.setIdProduit(rs.getInt("id_produit"));
                ligne.setQuantite(rs.getInt("quantite"));
                ligne.setPrixUnitaireCommande(rs.getDouble("prix_unitaire_commande"));
                // Assure-toi que ton modèle a ce setter :
                ligne.setNomProduit(rs.getString("nom_produit"));

                lignes.add(ligne);
            }
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

  return getLignesCommandeByCommandeId(idCommande);
}

    
}