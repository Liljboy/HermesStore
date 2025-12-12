package model;
// L'import de model.Produit est inutile ici car vous n'utilisez pas directement la classe Produit.

public class LigneCommande {
    private int idLigneCommande;
    private int idCommande;
    private int idProduit;
    
    // 🚩 Nom de champ corrigé en 'nomProduit' (convention Java)
    private String nomProduit; 
    
    private int quantite;
    private double prixUnitaireCommande;
    private double sousTotal; // optionnel, peut être calculé

    public LigneCommande() {}

    // 🚩 Constructeur mis à jour pour initialiser le champ nomProduit
    public LigneCommande(int idCommande, int idProduit, int quantite, double prixUnitaireCommande, String nomProduit) {
        this.idCommande = idCommande;
        this.idProduit = idProduit;
        this.nomProduit = nomProduit ; // Affectation correcte
        this.quantite = quantite;
        this.prixUnitaireCommande = prixUnitaireCommande;
        this.sousTotal = quantite * prixUnitaireCommande;
    }

    // Getters et Setters
    public int getIdLigneCommande() { return idLigneCommande; }
    public void setIdLigneCommande(int idLigneCommande) { this.idLigneCommande = idLigneCommande; }

    public int getIdCommande() { return idCommande; }
    public void setIdCommande(int idCommande) { this.idCommande = idCommande; }

    public int getIdProduit() { return idProduit; }
    public void setIdProduit(int idProduit) { this.idProduit = idProduit; }

    public int getQuantite() { return quantite; }
    public void setQuantite(int quantite) { 
        this.quantite = quantite; 
        this.sousTotal = this.quantite * this.prixUnitaireCommande;
    }
    
    // 🚩 Getter corrigé pour correspondre au nouveau nom de champ (nomProduit)
    public String getNomProduit() {
        return nomProduit;
    }
    
    // 🚩 AJOUT INDISPENSABLE pour que le DAO puisse définir la valeur lue par la BDD
    public void setNomProduit(String nomProduit) {
        this.nomProduit = nomProduit;
    }


    public double getPrixUnitaireCommande() { return prixUnitaireCommande; }
    public void setPrixUnitaireCommande(double prixUnitaireCommande) { 
        this.prixUnitaireCommande = prixUnitaireCommande; 
        this.sousTotal = this.quantite * this.prixUnitaireCommande;
    }

    public double getSousTotal() { return sousTotal; }
}