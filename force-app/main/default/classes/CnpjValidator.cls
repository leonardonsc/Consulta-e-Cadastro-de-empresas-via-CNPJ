public with sharing class CnpjValidator {

    private static final Pattern CNPJ_BASE_PATTERN =
        Pattern.compile('^[A-Z0-9]{12}$');

    private static final Pattern CNPJ_COMPLETO_PATTERN =
        Pattern.compile('^[A-Z0-9]{12}[0-9]{2}$');

    public static String normalize(String cnpj) {
        if (String.isBlank(cnpj)) {
            return '';
        }
        return cnpj.toUpperCase().replaceAll('[^A-Z0-9]', '');
    }

    public static String format(String cnpj) {
        String value = normalize(cnpj);

        if (value.length() != 14) {
            return value;
        }

        return value.substring(0, 2) + '.' +
               value.substring(2, 5) + '.' +
               value.substring(5, 8) + '/' +
               value.substring(8, 12) + '-' +
               value.substring(12, 14);
    }

    public static Boolean isFormatValid(String cnpj) {
        String value = normalize(cnpj);
        return value.length() == 14 && CNPJ_COMPLETO_PATTERN.matcher(value).matches();
    }

    public static Boolean isValid(String cnpj) {
        String value = normalize(cnpj);

        if (value.length() != 14 || !CNPJ_COMPLETO_PATTERN.matcher(value).matches()) {
            return false;
        }

        String base = value.substring(0, 12);
        String dvInformado = value.substring(12, 14);
        String dvCalculado = calculateDv(base);

        return dvInformado == dvCalculado;
    }

    public static String calculateDv(String base12) {
        String base = normalize(base12);

        if (base.length() != 12 || !CNPJ_BASE_PATTERN.matcher(base).matches()) {
            throw new AuraHandledException(
                'Base do CNPJ inválida. Informe 12 caracteres alfanuméricos.'
            );
        }

        Integer dv1 = calculateDvPartial(
            base,
            new List<Integer>{5,4,3,2,9,8,7,6,5,4,3,2}
        );

        Integer dv2 = calculateDvPartial(
            base + String.valueOf(dv1),
            new List<Integer>{6,5,4,3,2,9,8,7,6,5,4,3,2}
        );

        return String.valueOf(dv1) + String.valueOf(dv2);
    }

    private static Integer calculateDvPartial(String value, List<Integer> pesos) {
        Integer soma = 0;

        for (Integer i = 0; i < value.length(); i++) {
            Integer ascii = value.substring(i, i + 1).charAt(0);
            Integer valorCalculo = ascii - 48;
            soma += valorCalculo * pesos[i];
        }

        Integer resto = Math.mod(soma, 11);
        Integer dv = 11 - resto;

        if (dv == 10 || dv == 11) {
            dv = 0;
        }

        return dv;
    }
}