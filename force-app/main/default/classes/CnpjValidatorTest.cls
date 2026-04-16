@IsTest
private class CnpjValidatorTest {

    @IsTest
    static void testNormalize() {
        System.assertEquals('12ABC34501DE35', CnpjValidator.normalize('12.ABC.345/01DE-35'));
        System.assertEquals('', CnpjValidator.normalize(null));
    }

    @IsTest
    static void testFormat() {
        System.assertEquals('12.ABC.345/01DE-35', CnpjValidator.format('12ABC34501DE35'));
        System.assertEquals('12ABC', CnpjValidator.format('12ABC'));
    }

    @IsTest
    static void testIsFormatValid() {
        System.assertEquals(true, CnpjValidator.isFormatValid('12ABC34501DE35'));
        System.assertEquals(true, CnpjValidator.isFormatValid('63554067000198'));
        System.assertEquals(false, CnpjValidator.isFormatValid('12ABC34501DE3A'));
        System.assertEquals(false, CnpjValidator.isFormatValid('123'));
    }

    @IsTest
    static void testCalculateDvAlpha() {
        System.assertEquals('35', CnpjValidator.calculateDv('12ABC34501DE'));
    }

    @IsTest
    static void testCalculateDvNumeric() {
        String dv = CnpjValidator.calculateDv('635540670001');
        System.assertEquals(2, dv.length());
    }

    @IsTest
    static void testCalculateDvInvalidBase() {
        try {
            CnpjValidator.calculateDv('123');
            System.assert(false, 'Era esperada AuraHandledException.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage().contains('Base do CNPJ inválida'));
        }
    }

    @IsTest
    static void testIsValid() {
        System.assertEquals(true, CnpjValidator.isValid('12ABC34501DE35'));
        System.assertEquals(true, CnpjValidator.isValid('12.ABC.345/01DE-35'));
        System.assertEquals(false, CnpjValidator.isValid('12ABC34501DE36'));
        System.assertEquals(false, CnpjValidator.isValid('12ABC34501DE3A'));
        System.assertEquals(false, CnpjValidator.isValid('123'));
    }
}