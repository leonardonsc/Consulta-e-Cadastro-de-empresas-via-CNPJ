@IsTest
private class ReceitaWsServiceTest {

    @IsTest
    static void testConsultarCnpjInvalido() {
        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('123');
        Test.stopTest();

        System.assertEquals(false, dto.success);
        System.assertEquals('CNPJ inválido. Verifique formato e dígitos verificadores.', dto.message);
    }

    @IsTest
    static void testConsultarCnpjSucessoCompleto() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('63.554.067/0001-98');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals('Consulta realizada com sucesso.', dto.message);
        System.assertEquals('EMPRESA TESTE LTDA', dto.razaoSocial);
        System.assertEquals('63.554.067/0001-98', dto.cnpj);
        System.assertEquals('1133334444', dto.phone);
        System.assertEquals('ATIVA', dto.statusCadastral);
        System.assertEquals('10/08/1999', dto.abertura);
        System.assertEquals('SAO PAULO', dto.billingCity);
        System.assertEquals('SP', dto.billingState);
        System.assertEquals('04576-010', dto.billingPostalCode);
        System.assertEquals('AV JORN ROBERTO MARINHO, 85, ANDAR 14, CIDADE MONCOES', dto.billingStreet);
        System.assertEquals('DESENVOLVIMENTO DE SOFTWARE', dto.atividadePrincipal);
    }

    @IsTest
    static void testConsultarCnpjSemStatusApi() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('17184037000110');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals('EMPRESA SEM STATUS', dto.razaoSocial);
        System.assertEquals(null, dto.atividadePrincipal);
    }

    @IsTest
    static void testConsultarCnpjErroDeNegocio() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('11222333000181');
        Test.stopTest();

        System.assertEquals(false, dto.success);
        System.assertEquals('CNPJ nao encontrado.', dto.message);
    }

    @IsTest
    static void testConsultarCnpjBodyNull() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('22333444000181');
        Test.stopTest();

        System.assertEquals(false, dto.success);
        System.assertEquals('Resposta vazia da API.', dto.message);
    }

    @IsTest
    static void testConsultarCnpjHttpDiferenteDe200() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('33444555000181');
        Test.stopTest();

        System.assertEquals(false, dto.success);
        System.assertEquals('Erro ao consultar a API. Status HTTP: 429', dto.message);
    }

    @IsTest
    static void testConsultarCnpjJsonMalformado() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('44555666000181');
        Test.stopTest();

        System.assertEquals(false, dto.success);
        System.assert(dto.message.contains('Erro ao consultar a API:'));
    }

    @IsTest
    static void testConsultarCnpjAtividadeVaziaEnderecoParcial() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('55666777000181');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals('EMPRESA PARCIAL', dto.razaoSocial);
        System.assertEquals('RUA A', dto.billingStreet);
        System.assertEquals(null, dto.atividadePrincipal);
    }

    @IsTest
    static void testConsultarCnpjAtividadeTipoInvalido() {
        Test.setMock(HttpCalloutMock.class, new ReceitaWsServiceMock());

        Test.startTest();
        CnpjEmpresaDTO dto = ReceitaWsService.consultarCnpj('66777888000181');
        Test.stopTest();

        System.assertEquals(true, dto.success);
        System.assertEquals('EMPRESA TIPO INVALIDO', dto.razaoSocial);
        System.assertEquals(null, dto.atividadePrincipal);
    }
}