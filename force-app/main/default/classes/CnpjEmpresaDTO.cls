public class CnpjEmpresaDTO {
    @AuraEnabled public Boolean success { get; set; }
    @AuraEnabled public String message { get; set; }
    @AuraEnabled public Boolean foundInSalesforce { get; set; }
    @AuraEnabled public Id accountId { get; set; }

    @AuraEnabled public String razaoSocial { get; set; }
    @AuraEnabled public String cnpj { get; set; }
    @AuraEnabled public String billingStreet { get; set; }
    @AuraEnabled public String billingCity { get; set; }
    @AuraEnabled public String billingState { get; set; }
    @AuraEnabled public String billingPostalCode { get; set; }
    @AuraEnabled public String phone { get; set; }
    @AuraEnabled public String statusCadastral { get; set; }
    @AuraEnabled public String abertura { get; set; }
    @AuraEnabled public String atividadePrincipal { get; set; }

    public CnpjEmpresaDTO() {
        success = false;
        foundInSalesforce = false;
    }
}