public with sharing class AccountCnpjService {

    public static Account buscarPorCnpj(String cnpjNormalizado) {
        List<Account> contas = [
            SELECT Id, Name, CNPJ__c, BillingStreet, BillingCity, BillingState,
                   BillingPostalCode, Phone, Status_Cadastral__c,
                   Data_Abertura__c, Atividade_Principal__c
            FROM Account
            WHERE CNPJ__c = :cnpjNormalizado
            LIMIT 1
        ];

        return contas.isEmpty() ? null : contas[0];
    }

    public static CnpjEmpresaDTO accountToDto(Account acc) {
        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();
        dto.success = true;
        dto.foundInSalesforce = true;
        dto.accountId = acc.Id;
        dto.razaoSocial = acc.Name;
        dto.cnpj = CnpjValidator.format(acc.CNPJ__c);
        dto.billingStreet = acc.BillingStreet;
        dto.billingCity = acc.BillingCity;
        dto.billingState = acc.BillingState;
        dto.billingPostalCode = acc.BillingPostalCode;
        dto.phone = acc.Phone;
        dto.statusCadastral = (String) acc.get('Status_Cadastral__c');
        dto.abertura = (String) acc.get('Data_Abertura__c');
        dto.atividadePrincipal = (String) acc.get('Atividade_Principal__c');
        dto.message = 'Registro encontrado no Salesforce.';
        return dto;
    }

    public static Id salvarOuAtualizar(CnpjEmpresaDTO dto) {
        String cnpjNormalizado = CnpjValidator.normalize(dto.cnpj);

        if (!CnpjValidator.isValid(cnpjNormalizado)) {
            throw new AuraHandledException(
                'CNPJ inválido para salvar. Verifique formato e dígitos verificadores.'
            );
        }

        Account acc = buscarPorCnpj(cnpjNormalizado);

        if (acc == null) {
            acc = new Account();
            acc.CNPJ__c = cnpjNormalizado;
        }

        acc.Name = dto.razaoSocial;
        acc.BillingStreet = dto.billingStreet;
        acc.BillingCity = dto.billingCity;
        acc.BillingState = dto.billingState;
        acc.BillingPostalCode = dto.billingPostalCode;
        acc.Phone = dto.phone;
        acc.put('Status_Cadastral__c', dto.statusCadastral);
        acc.put('Data_Abertura__c', dto.abertura);
        acc.put('Atividade_Principal__c', dto.atividadePrincipal);

        upsert acc;
        return acc.Id;
    }
}