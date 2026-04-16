public with sharing class CnpjConsultaController {

    @AuraEnabled(cacheable=false)
    public static CnpjEmpresaDTO consultarCnpj(String cnpj) {
        System.debug('=== CNPJ recebido no controller === ' + cnpj);

        String cnpjNormalizado = CnpjValidator.normalize(cnpj);
        System.debug('=== CNPJ normalizado === ' + cnpjNormalizado);

        if (String.isBlank(cnpjNormalizado)) {
            throw new AuraHandledException('CNPJ não informado.');
        }

        try {
            Account contaExistente = AccountCnpjService.buscarPorCnpj(cnpjNormalizado);

            if (contaExistente != null) {
                CnpjEmpresaDTO dtoSalesforce = AccountCnpjService.accountToDto(contaExistente);
                System.debug('=== DTO retornado do Salesforce === ' + JSON.serialize(dtoSalesforce));
                return dtoSalesforce;
            }

            CnpjEmpresaDTO dtoApi = ReceitaWsService.consultarCnpj(cnpjNormalizado);
            System.debug('=== DTO retornado pela API === ' + JSON.serialize(dtoApi));
            return dtoApi;

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            System.debug('=== ERRO NO CONTROLLER === ' + e.getMessage());
            throw new AuraHandledException('Erro ao consultar CNPJ: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Id salvarConta(String dadosEmpresaJson) {
        if (String.isBlank(dadosEmpresaJson)) {
            throw new AuraHandledException('Nenhum dado foi enviado para salvar.');
        }

        try {
            CnpjEmpresaDTO dto =
                (CnpjEmpresaDTO) JSON.deserialize(dadosEmpresaJson, CnpjEmpresaDTO.class);

            System.debug('=== DTO recebido para salvar === ' + JSON.serialize(dto));

            Id accountId = AccountCnpjService.salvarOuAtualizar(dto);

            System.debug('=== Account salva com ID === ' + accountId);
            return accountId;

        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            System.debug('=== ERRO AO SALVAR ACCOUNT === ' + e.getMessage());
            throw new AuraHandledException('Erro ao salvar conta: ' + e.getMessage());
        }
    }
}