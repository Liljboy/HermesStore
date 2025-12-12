package dao;

import model.Commande;
import model.LigneCommande;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CommandeDAO {

    public static int getCommandesValidees() {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }
    // Supposons que DBConnection.getConnection() est correctement défini

    public static double getVentesTotalesAujourdHui() {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }

    public static int getCommandesEnAttente() {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }

    // ===========================================
    // 🔸 Méthode utilitaire de lecture (Mapper)
    // ===========================================
    /**
     * Mappe un ResultSet à un objet Commande, y compris le nouveau champ moncashTransactionId.
     */
    private Commande mapResultSetToCommande(ResultSet rs) throws SQLException {
        Commande commande = new Commande();
        commande.setIdCommande(rs.getInt("idCommande"));
        commande.setIdClient(rs.getInt("idClient"));
        commande.setDateCommande(rs.getTimestamp("dateCommande"));
        commande.setMontantTotal(rs.getDouble("montantTotal"));
       commande.setAdresseLivraison(rs.getString("adresseLivraison"));
         commande.setStatutCommande(rs.getString("statutCommande")); 

        commande.setModePaiement(rs.getString("modePaiement"));
        
        
        // NOUVEAU : Lecture du moncashTransactionId
        try {
            commande.setMoncashTransactionId(rs.getString("moncashTransactionId"));
        } catch (SQLException e) {
            // La colonne n'existe pas ou la DB n'a pas été migrée, on ignore.
        }
        
        return commande;
    }


    // ===========================================
    // 🔸 Récupération de toutes les commandes
    // ===========================================
    public List<Commande> getAllCommandes() {
        List<Commande> commandes = new ArrayList<>();
        String sql = "SELECT idCommande, idClient, dateCommande, montantTotal, adresseLivraison, modePaiement, moncashTransactionId, statutCommande FROM commande";

        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {

            while (rs.next()) {
                commandes.add(mapResultSetToCommande(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return commandes;
    }

    // ===========================================
    // 🔸 Insertion de la commande
    // ===========================================
    public int insererCommande(Commande commande) {
        int idCommande = -1;
        String sql = "INSERT INTO commande (idClient, montantTotal, adresseLivraison, modePaiement, moncashTransactionId) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            pst.setInt(1, commande.getIdClient());
            pst.setDouble(2, commande.getMontantTotal());
            pst.setString(3, commande.getAdresseLivraison());
            pst.setString(4, commande.getModePaiement());
            pst.setString(5, commande.getMoncashTransactionId());

            int affectedRows = pst.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("La création de la commande a échoué, aucune ligne affectée.");
            }

            try (ResultSet generatedKeys = pst.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    idCommande = generatedKeys.getInt(1);
                    commande.setIdCommande(idCommande);
                } else {
                    throw new SQLException("La création de la commande a échoué, aucun ID obtenu.");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return idCommande;
    }

    // ===========================================
    // 🔸 Récupération des commandes par client
    // 🚩 Renommage de getCommandesParClient en getCommandesByClientId pour la cohérence
    // ===========================================
    public List<Commande> getCommandesByClientId(int idClient) {
        List<Commande> commandes = new ArrayList<>();
        String sql = "SELECT idCommande, idClient, dateCommande, montantTotal, adresseLivraison, modePaiement, moncashTransactionId, statutCommande FROM commande WHERE idClient = ? ORDER BY dateCommande DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setInt(1, idClient);
            try (ResultSet rs = pst.executeQuery()) {
                while (rs.next()) {
                    commandes.add(mapResultSetToCommande(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return commandes;
    }

    // ===========================================
    // 🔸 NOUVEAU : Mise à jour pour MonCash
    // ===========================================
    public boolean updateMonCashTransaction(int idCommande, String transactionId) {
        String sql = "UPDATE commande SET moncashTransactionId = ? WHERE idCommande = ? AND modePaiement = 'MonCash'";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement pst = con.prepareStatement(sql)) {

            pst.setString(1, transactionId);
            pst.setInt(2, idCommande);

            int affectedRows = pst.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

   public boolean updateStatutCommande(int idCommande, String nouveauStatut) {
    // Cette requête met à jour le statut dans la base de données
    String sql = "UPDATE commande SET statutCommande = ? WHERE idCommande = ?";
    
    try (Connection con = DBConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {

        // 1. Définir le nouveau statut (Validée ou En attente)
        pst.setString(1, nouveauStatut);
        // 2. Définir l'ID de la commande à mettre à jour
        pst.setInt(2, idCommande);

        int affectedRows = pst.executeUpdate();
        
        // Retourne true si au moins une ligne a été affectée (mise à jour)
        return affectedRows > 0;

    } catch (SQLException e) {
        System.err.println("Erreur lors de la mise à jour du statut de la commande ID " + idCommande);
        e.printStackTrace();
        return false;
    }
}
public Commande getCommandeById(int idCommande) {
    String sql = "SELECT idCommande, idClient, dateCommande, montantTotal, "
               + "adresseLivraison, modePaiement, moncashTransactionId, statutCommande "
               + "FROM commande WHERE idCommande = ?";

    try (Connection con = DBConnection.getConnection();
         PreparedStatement pst = con.prepareStatement(sql)) {

        pst.setInt(1, idCommande);

        try (ResultSet rs = pst.executeQuery()) {
            if (rs.next()) {
                return mapResultSetToCommande(rs);
            }
        }

    } catch (SQLException e) {
        e.printStackTrace();
    }

    return null;
}

    public List<LigneCommande> getLignesParCommande(int idCommande) {
        throw new UnsupportedOperationException("Not supported yet."); // Generated from nbfs://nbhost/SystemFileSystem/Templates/Classes/Code/GeneratedMethodBody
    }


}