package model;

import java.sql.Timestamp;
import java.util.List;

public class Commande {
    private int idCommande;
    private int idClient;
    private Timestamp dateCommande;
    private double montantTotal;
    private String adresseLivraison;
    private String modePaiement; 
    private String statutCommande;
    
    // NOUVEAU: Champ pour stocker l'ID de transaction MonCash (pour la vérification)
    private String moncashTransactionId; 
    
    private List<LigneCommande> lignes; // optionnel, pour inclure les lignes

    // Constructeurs
    public Commande() {
        // Initialisation par défaut : aucun mode défini, doit être défini par setter
        this.modePaiement = null; 
    }

    /**
     * Constructeur pour l'insertion initiale.
     */
    public Commande(int idClient, double montantTotal, String adresseLivraison, String modePaiement,String statutCommande) {
        this.idClient = idClient;
        this.montantTotal = montantTotal;
        this.adresseLivraison = adresseLivraison;
        this.modePaiement = modePaiement; // Le mode est maintenant passé en paramètre
        this. statutCommande= statutCommande;
    }

    // ===================================
    // Getters et Setters
    // ===================================
    
    public int getIdCommande() { return idCommande; }
    public void setIdCommande(int idCommande) { this.idCommande = idCommande; }
    
public String getAdresseLivraison() { return adresseLivraison; }
    public void setAdresseLivraison(String adresseLivraison) { this.adresseLivraison = adresseLivraison; }
    
    public int getIdClient() { return idClient; }
    public void setIdClient(int idClient) { this.idClient = idClient; }

    public Timestamp getDateCommande() { return dateCommande; }
    public void setDateCommande(Timestamp dateCommande) { this.dateCommande = dateCommande; }

    public double getMontantTotal() { return montantTotal; }
    public void setMontantTotal(double montantTotal) { this.montantTotal = montantTotal; }

public String getStatutCommande() { 
    return statutCommande; 
}

public void setStatutCommande(String statutCommande) { 
    this.statutCommande = statutCommande; 
}


    // Mode Paiement (maintenant dynamique)
    public String getModePaiement() { return modePaiement; }
    public void setModePaiement(String modePaiement) { this.modePaiement = modePaiement; }

    // MonCash Transaction ID
    public String getMoncashTransactionId() { return moncashTransactionId; }
    public void setMoncashTransactionId(String moncashTransactionId) { this.moncashTransactionId = moncashTransactionId; }

    public List<LigneCommande> getLignes() { return lignes; }
    public void setLignes(List<LigneCommande> lignes) { this.lignes = lignes; }
}