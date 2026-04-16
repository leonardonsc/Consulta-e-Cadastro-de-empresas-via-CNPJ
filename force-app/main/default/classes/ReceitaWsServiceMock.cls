@IsTest
global class ReceitaWsServiceMock implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');

        String endpoint = req.getEndpoint();

        // sucesso completo
        if (endpoint.contains('/v1/cnpj/63554067000198')) {
            res.setStatusCode(200);
            res.setBody('{' +
                '"status":"OK",' +
                '"nome":"EMPRESA TESTE LTDA",' +
                '"cnpj":"63554067000198",' +
                '"telefone":"1133334444",' +
                '"situacao":"ATIVA",' +
                '"abertura":"10/08/1999",' +
                '"municipio":"SAO PAULO",' +
                '"uf":"SP",' +
                '"cep":"04576-010",' +
                '"logradouro":"AV JORN ROBERTO MARINHO",' +
                '"numero":"85",' +
                '"complemento":"ANDAR 14",' +
                '"bairro":"CIDADE MONCOES",' +
                '"atividade_principal":[{"text":"DESENVOLVIMENTO DE SOFTWARE"}]' +
            '}');
            return res;
        }

        // sucesso com status null
        if (endpoint.contains('/v1/cnpj/17184037000110')) {
            res.setStatusCode(200);
            res.setBody('{' +
                '"nome":"EMPRESA SEM STATUS",' +
                '"cnpj":"17184037000110",' +
                '"telefone":"1130000000",' +
                '"situacao":"ATIVA",' +
                '"abertura":"01/01/2001",' +
                '"municipio":"BELO HORIZONTE",' +
                '"uf":"MG",' +
                '"cep":"30000-000",' +
                '"logradouro":"RUA TESTE",' +
                '"numero":"100",' +
                '"complemento":"",' +
                '"bairro":"CENTRO"' +
            '}');
            return res;
        }

        // erro de negócio da API
        if (endpoint.contains('/v1/cnpj/11222333000181')) {
            res.setStatusCode(200);
            res.setBody('{' +
                '"status":"ERROR",' +
                '"message":"CNPJ nao encontrado."' +
            '}');
            return res;
        }

        // body nulo
        if (endpoint.contains('/v1/cnpj/22333444000181')) {
            res.setStatusCode(200);
            res.setBody('null');
            return res;
        }

        // http != 200
        if (endpoint.contains('/v1/cnpj/33444555000181')) {
            res.setStatusCode(429);
            res.setBody('{"message":"Too Many Requests"}');
            return res;
        }

        // json malformado
        if (endpoint.contains('/v1/cnpj/44555666000181')) {
            res.setStatusCode(200);
            res.setBody('{"status":"OK",');
            return res;
        }

        // atividade principal vazia e endereço parcial
        if (endpoint.contains('/v1/cnpj/55666777000181')) {
            res.setStatusCode(200);
            res.setBody('{' +
                '"status":"OK",' +
                '"nome":"EMPRESA PARCIAL",' +
                '"cnpj":"55666777000181",' +
                '"telefone":"",' +
                '"situacao":"ATIVA",' +
                '"abertura":"02/02/2002",' +
                '"municipio":"SALVADOR",' +
                '"uf":"BA",' +
                '"cep":"40000-000",' +
                '"logradouro":"RUA A",' +
                '"numero":"",' +
                '"complemento":"",' +
                '"bairro":"",' +
                '"atividade_principal":[]' +
            '}');
            return res;
        }

        // activity_principal tipo inválido
        if (endpoint.contains('/v1/cnpj/66777888000181')) {
            res.setStatusCode(200);
            res.setBody('{' +
                '"status":"OK",' +
                '"nome":"EMPRESA TIPO INVALIDO",' +
                '"cnpj":"66777888000181",' +
                '"telefone":"1144445555",' +
                '"situacao":"ATIVA",' +
                '"abertura":"03/03/2003",' +
                '"municipio":"CURITIBA",' +
                '"uf":"PR",' +
                '"cep":"80000-000",' +
                '"logradouro":"RUA B",' +
                '"numero":"20",' +
                '"complemento":"SALA 3",' +
                '"bairro":"CENTRO",' +
                '"atividade_principal":"texto_invalido"' +
            '}');
            return res;
        }

        // fallback
        res.setStatusCode(200);
        res.setBody('{' +
            '"status":"OK",' +
            '"nome":"EMPRESA PADRAO",' +
            '"cnpj":"77888999000181",' +
            '"telefone":"1199999999",' +
            '"situacao":"ATIVA",' +
            '"abertura":"04/04/2004",' +
            '"municipio":"RECIFE",' +
            '"uf":"PE",' +
            '"cep":"50000-000",' +
            '"logradouro":"RUA PADRAO",' +
            '"numero":"10",' +
            '"complemento":"SALA 1",' +
            '"bairro":"CENTRO",' +
            '"atividade_principal":[{"text":"SERVICOS"}]' +
        '}');
        return res;
    }
}