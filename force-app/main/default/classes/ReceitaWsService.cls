public with sharing class ReceitaWsService {

    /*
     * Consulta os dados de uma empresa na API ReceitaWS a partir do CNPJ.
     * Normaliza o CNPJ
     * Valida formato e dígitos verificadores
     * Faz o callout HTTP
     * Interpreta a resposta JSON
     * Converte os dados em CnpjEmpresaDTO
     *
     * Observação:
     * Retorna DTO com success=false em casos de erro controlado.
     */

    //private static final String NAMED_CREDENTIAL = 'callout:ReceitaWsApi';

    public static CnpjEmpresaDTO consultarCnpj(String cnpj) {
        CnpjEmpresaDTO dto = new CnpjEmpresaDTO();

        String cnpjNormalizado = CnpjValidator.normalize(cnpj);

        if (!CnpjValidator.isValid(cnpjNormalizado)) {
            dto.message = 'CNPJ inválido. Verifique formato e dígitos verificadores.';
            return dto;
        }

        String endpoint = 'https://www.receitaws.com.br/v1/cnpj/';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint + cnpjNormalizado);
        req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);

        Http http = new Http();

        try {
            HttpResponse res = http.send(req);

            System.debug('=== STATUS API === ' + res.getStatusCode());
            System.debug('=== BODY API === ' + res.getBody());

            if (res.getStatusCode() != 200) {
                dto.message = 'Erro ao consultar a API. Status HTTP: ' + res.getStatusCode();
                return dto;
            }

            Map<String, Object> body =
                (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

            if (body == null) {
                dto.message = 'Resposta vazia da API.';
                return dto;
            }

            String statusApi = (String) body.get('status');
            if (statusApi != null && statusApi.toLowerCase() == 'error') {
                dto.message = (String) body.get('message');
                return dto;
            }

            dto.razaoSocial = (String) body.get('nome');
            dto.cnpj = CnpjValidator.format((String) body.get('cnpj'));
            dto.phone = (String) body.get('telefone');
            dto.statusCadastral = (String) body.get('situacao');
            dto.abertura = (String) body.get('abertura');
            dto.billingCity = (String) body.get('municipio');
            dto.billingState = (String) body.get('uf');
            dto.billingPostalCode = (String) body.get('cep');

            String logradouro = (String) body.get('logradouro');
            String numero = (String) body.get('numero');
            String complemento = (String) body.get('complemento');
            String bairro = (String) body.get('bairro');

            List<String> partesEndereco = new List<String>();
            if (!String.isBlank(logradouro)) partesEndereco.add(logradouro);
            if (!String.isBlank(numero)) partesEndereco.add(numero);
            if (!String.isBlank(complemento)) partesEndereco.add(complemento);
            if (!String.isBlank(bairro)) partesEndereco.add(bairro);

            dto.billingStreet = String.join(partesEndereco, ', ');

            Object atividadeObj = body.get('atividade_principal');
            if (atividadeObj != null && atividadeObj instanceof List<Object>) {
                List<Object> atividades = (List<Object>) atividadeObj;
                if (!atividades.isEmpty()) {
                    Map<String, Object> primeira = (Map<String, Object>) atividades[0];
                    dto.atividadePrincipal = (String) primeira.get('text');
                }
            }

            dto.success = true;
            dto.message = 'Consulta realizada com sucesso.';
            return dto;

        } catch (Exception e) {
            System.debug('=== ERRO API === ' + e.getMessage());
            dto.message = 'Erro ao consultar a API: ' + e.getMessage();
            return dto;
        }
    }
}