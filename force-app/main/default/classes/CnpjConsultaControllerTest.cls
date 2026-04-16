@IsTest
private class CnpjConsultaControllerTest {

    private static CnpjEmpresaDTO criarDto() {
        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();
        dto.razaoSocial = 'Empresa Controller Teste';
        dto.cnpj = '63.554.067/0001-98';
        dto.billingStreet = 'Rua Controller';
        dto.billingCity = 'Salvador';
        dto.billingState = 'BA';
        dto.billingPostalCode = '40000-000';
        dto.phone = '71999999999';
        dto.statusCadastral = 'ATIVA';
        dto.abertura = '10/10/2010';
        dto.atividadePrincipal = 'Tecnologia';
        return dto;
    }

    @IsTest
    static void testConsultarCnpjNaoInformado() {
        Test.startTest();
        try {
            CnpjConsultaController.consultarCnpj(null);
            System.assert(false, 'Era esperada AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assertEquals('CNPJ não informado.', e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testConsultarCnpjEncontradoNoSalesforce() {
        Account acc = new Account(
            Name = 'Empresa Existente',
            CNPJ__c = '12ABC34501DE35'
        );
        insert acc;

        Test.startTest();
        CnpjEmpresaDTO dto = CnpjConsultaController.consultarCnpj('12.ABC.345/01DE-35');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals(true, dto.foundInSalesforce);
        System.assertEquals(acc.Id, dto.accountId);
    }

    @IsTest
    static void testConsultarCnpjViaApi() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = CnpjConsultaController.consultarCnpj('63.554.067/0001-98');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals('EMPRESA TESTE LTDA', dto.razaoSocial);
    }

    @IsTest
    static void testSalvarContaJsonVazio() {
        Test.startTest();
        try {
            CnpjConsultaController.salvarConta(null);
            System.assert(false, 'Era esperada AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assertEquals('Nenhum dado foi enviado para salvar.', e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testSalvarContaNova() {
        CnpjEmpresaDTO dto = criarDto();

        Test.startTest();
        Id accId = CnpjConsultaController.salvarConta(JSON.serialize(dto));
        Test.stopTest();

        Account acc = [
            SELECT Id, CNPJ__c
            FROM Account
            WHERE Id = :accId
        ];

        System.assertEquals('63554067000198', acc.CNPJ__c);
    }

    @IsTest
    static void testSalvarContaAtualizacao() {
        Account acc = new Account(
            Name = 'Empresa antiga',
            CNPJ__c = '63554067000198'
        );
        insert acc;

        CnpjEmpresaDTO dto = criarDto();
        dto.razaoSocial = 'Empresa atualizada';

        Test.startTest();
        Id accId = CnpjConsultaController.salvarConta(JSON.serialize(dto));
        Test.stopTest();

        Account atualizado = [
            SELECT Name
            FROM Account
            WHERE Id = :accId
        ];

        System.assertEquals('Empresa atualizada', atualizado.Name);
    }

    @IsTest
    static void testSalvarContaJsonInvalido() {
        Test.startTest();
        try {
            CnpjConsultaController.salvarConta('json_invalido');
            System.assert(false, 'Era esperada AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Erro ao salvar conta'));
        }
        Test.stopTest();
    }
}