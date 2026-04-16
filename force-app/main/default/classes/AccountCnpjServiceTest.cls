@IsTest
private class AccountCnpjServiceTest {

    private static CnpjEmpresaDTO criarDtoPadrao() {
        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();
        dto.razaoSocial = 'Empresa Teste LTDA';
        dto.cnpj = '63.554.067/0001-98';
        dto.billingStreet = 'Rua Teste, 123';
        dto.billingCity = 'Salvador';
        dto.billingState = 'BA';
        dto.billingPostalCode = '40000-000';
        dto.phone = '71999999999';
        dto.statusCadastral = 'ATIVA';
        dto.abertura = '10/08/1999';
        dto.atividadePrincipal = 'Desenvolvimento de software';
        return dto;
    }

    @IsTest
    static void testBuscarPorCnpjEncontrandoConta() {
        Account acc = new Account(
            Name = 'Empresa Existente',
            CNPJ__c = '63554067000198',
            BillingStreet = 'Rua A',
            BillingCity = 'Salvador',
            BillingState = 'BA',
            BillingPostalCode = '40000-000',
            Phone = '71999999999'
        );
        acc.put('Status_Cadastral__c', 'ATIVA');
        acc.put('Data_Abertura__c', '10/08/1999');
        acc.put('Atividade_Principal__c', 'Comercio');
        insert acc;

        Test.startTest();
        Account resultado = AccountCnpjService.buscarPorCnpj('63554067000198');
        Test.stopTest();

        System.assertNotEquals(null, resultado);
        System.assertEquals(acc.Id, resultado.Id);
    }

    @IsTest
    static void testBuscarPorCnpjSemEncontrarConta() {
        Test.startTest();
        Account resultado = AccountCnpjService.buscarPorCnpj('99999999000199');
        Test.stopTest();

        System.assertEquals(null, resultado);
    }

    @IsTest
    static void testAccountToDto() {
        Account acc = new Account(
            Name = 'Empresa DTO',
            CNPJ__c = '12ABC34501DE35',
            BillingStreet = 'Rua DTO, 10',
            BillingCity = 'Feira de Santana',
            BillingState = 'BA',
            BillingPostalCode = '44000-000',
            Phone = '75999999999'
        );
        acc.put('Status_Cadastral__c', 'ATIVA');
        acc.put('Data_Abertura__c', '01/01/2000');
        acc.put('Atividade_Principal__c', 'Servicos');
        insert acc;

        Test.startTest();
        CnpjEmpresaDTO dto = AccountCnpjService.accountToDto(acc);
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals(true, dto.foundInSalesforce);
        System.assertEquals(acc.Id, dto.accountId);
        System.assertEquals('Empresa DTO', dto.razaoSocial);
        System.assertEquals('12.ABC.345/01DE-35', dto.cnpj);
        System.assertEquals('Rua DTO, 10', dto.billingStreet);
        System.assertEquals('Feira de Santana', dto.billingCity);
        System.assertEquals('BA', dto.billingState);
        System.assertEquals('44000-000', dto.billingPostalCode);
        System.assertEquals('75999999999', dto.phone);
        System.assertEquals('ATIVA', dto.statusCadastral);
        System.assertEquals('01/01/2000', dto.abertura);
        System.assertEquals('Servicos', dto.atividadePrincipal);
        System.assertEquals('Registro encontrado no Salesforce.', dto.message);
    }

    @IsTest
    static void testSalvarOuAtualizarCriandoNovaConta() {
        CnpjEmpresaDTO dto = criarDtoPadrao();

        Test.startTest();
        Id accountId = AccountCnpjService.salvarOuAtualizar(dto);
        Test.stopTest();

        Account acc = [
            SELECT Id, Name, CNPJ__c, BillingStreet, BillingCity, BillingState,
                   BillingPostalCode, Phone, Status_Cadastral__c,
                   Data_Abertura__c, Atividade_Principal__c
            FROM Account
            WHERE Id = :accountId
        ];

        System.assertEquals('Empresa Teste LTDA', acc.Name);
        System.assertEquals('63554067000198', acc.CNPJ__c);
        System.assertEquals('Rua Teste, 123', acc.BillingStreet);
        System.assertEquals('Salvador', acc.BillingCity);
        System.assertEquals('BA', acc.BillingState);
        System.assertEquals('40000-000', acc.BillingPostalCode);
        System.assertEquals('71999999999', acc.Phone);
        System.assertEquals('ATIVA', (String) acc.get('Status_Cadastral__c'));
        System.assertEquals('10/08/1999', (String) acc.get('Data_Abertura__c'));
        System.assertEquals('Desenvolvimento de software', (String) acc.get('Atividade_Principal__c'));
    }

    @IsTest
    static void testSalvarOuAtualizarAtualizandoContaExistente() {
        Account acc = new Account(
            Name = 'Empresa Antiga',
            CNPJ__c = '12ABC34501DE35',
            BillingCity = 'Cidade Antiga'
        );
        insert acc;

        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();
        dto.razaoSocial = 'Empresa Atualizada';
        dto.cnpj = '12.ABC.345/01DE-35';
        dto.billingStreet = 'Rua Nova, 500';
        dto.billingCity = 'Salvador';
        dto.billingState = 'BA';
        dto.billingPostalCode = '40100-000';
        dto.phone = '71988887777';
        dto.statusCadastral = 'ATIVA';
        dto.abertura = '15/09/2010';
        dto.atividadePrincipal = 'Consultoria';

        Test.startTest();
        Id accountId = AccountCnpjService.salvarOuAtualizar(dto);
        Test.stopTest();

        Account atualizado = [
            SELECT Id, Name, CNPJ__c, BillingStreet, BillingCity, BillingState,
                   BillingPostalCode, Phone, Status_Cadastral__c,
                   Data_Abertura__c, Atividade_Principal__c
            FROM Account
            WHERE Id = :accountId
        ];

        System.assertEquals(acc.Id, atualizado.Id);
        System.assertEquals('Empresa Atualizada', atualizado.Name);
        System.assertEquals('12ABC34501DE35', atualizado.CNPJ__c);
        System.assertEquals('Rua Nova, 500', atualizado.BillingStreet);
        System.assertEquals('Salvador', atualizado.BillingCity);
        System.assertEquals('BA', atualizado.BillingState);
        System.assertEquals('40100-000', atualizado.BillingPostalCode);
        System.assertEquals('71988887777', atualizado.Phone);
        System.assertEquals('ATIVA', (String) atualizado.get('Status_Cadastral__c'));
        System.assertEquals('15/09/2010', (String) atualizado.get('Data_Abertura__c'));
        System.assertEquals('Consultoria', (String) atualizado.get('Atividade_Principal__c'));
    }

    @IsTest
    static void testSalvarOuAtualizarCnpjInvalido() {
        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();
        dto.razaoSocial = 'Empresa Invalida';
        dto.cnpj = '123';

        Test.startTest();
        try {
            AccountCnpjService.salvarOuAtualizar(dto);
            System.assert(false, 'Era esperada AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('CNPJ inválido para salvar'));
        }
        Test.stopTest();
    }
}