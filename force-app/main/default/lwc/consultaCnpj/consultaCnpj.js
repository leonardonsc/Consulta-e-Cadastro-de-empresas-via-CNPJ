import { LightningElement, track } from 'lwc';
import consultarCnpj from '@salesforce/apex/CnpjConsultaController.consultarCnpj';
import salvarConta from '@salesforce/apex/CnpjConsultaController.salvarConta';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// Estado inicial do formulário
const EMPRESA_VAZIA = {
    razaoSocial: '',
    cnpj: '',
    billingStreet: '',
    billingCity: '',
    billingState: '',
    billingPostalCode: '',
    phone: '',
    statusCadastral: '',
    abertura: '',
    atividadePrincipal: '',
    accountId: null,
    foundInSalesforce: false,
    success: false,
    message: ''
};

export default class ConsultaCnpj extends LightningElement {
    cnpj = '';
    isLoading = false;

    @track empresa = { ...EMPRESA_VAZIA };

    // Controla quando a seção de dados da empresa deve aparecer
    get empresaPreenchida() {
        return !!this.empresa?.cnpj || !!this.empresa?.razaoSocial;
    }

    // Exibe botão de salvar apenas para nova conta
    get showSalvarButton() {
        return this.empresaPreenchida && !this.empresa.accountId;
    }

    // Exibe botão de atualizar apenas quando já existe Account
    get showAtualizarButton() {
        return !!this.empresa?.accountId;
    }

    // Remove máscara e caracteres especiais, preservando letras e números
    normalizarCnpj(valor) {
        return (valor || '')
            .toUpperCase()
            .replace(/[^A-Z0-9]/g, '')
            .slice(0, 14);
    }

    // Aplica máscara visual do CNPJ para exibição no input
    formatarCnpj(valor) {
        const cnpj = this.normalizarCnpj(valor);

        if (cnpj.length <= 2) return cnpj;
        if (cnpj.length <= 5) return cnpj.replace(/^(.{2})(.+)$/, '$1.$2');
        if (cnpj.length <= 8) return cnpj.replace(/^(.{2})(.{3})(.+)$/, '$1.$2.$3');
        if (cnpj.length <= 12) return cnpj.replace(/^(.{2})(.{3})(.{3})(.+)$/, '$1.$2.$3/$4');
        return cnpj.replace(/^(.{2})(.{3})(.{3})(.{4})(.{2})$/, '$1.$2.$3/$4-$5');
    }

    // Converte cada caractere para o valor usado no cálculo oficial do DV
    charParaValorDv(char) {
        return char.charCodeAt(0) - 48;
    }

    calcularDvParcial(valor, pesos) {
        let soma = 0;
        for (let i = 0; i < valor.length; i += 1) {
            soma += this.charParaValorDv(valor[i]) * pesos[i];
        }

        const resto = soma % 11;
        let dv = 11 - resto;

        if (dv === 10 || dv === 11) {
            dv = 0;
        }

        return String(dv);
    }

    // Calcula os 2 dígitos verificadores do CNPJ
    calcularDvCnpj(base12) {
        const base = this.normalizarCnpj(base12);

        if (!/^[A-Z0-9]{12}$/.test(base)) {
            throw new Error('Base do CNPJ inválida.');
        }

        const dv1 = this.calcularDvParcial(
            base,
            [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        );

        const dv2 = this.calcularDvParcial(
            base + dv1,
            [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]
        );

        return dv1 + dv2;
    }


    // Validação completa de formato + dígitos verificadores
    isCnpjValido(valor) {
        const cnpj = this.normalizarCnpj(valor);

        if (!/^[A-Z0-9]{12}[0-9]{2}$/.test(cnpj)) {
            return false;
        }

        const base = cnpj.substring(0, 12);
        const dvInformado = cnpj.substring(12, 14);
        const dvCalculado = this.calcularDvCnpj(base);

        return dvInformado === dvCalculado;
    }

    handleCnpjChange(event) {
        this.cnpj = this.formatarCnpj(event.target.value);
    }

    handleFieldChange(event) {
        const field = event.target.dataset.field;
        let value = event.target.value;

        if (field === 'cnpj') {
            value = this.formatarCnpj(value);
        }

        this.empresa = {
            ...this.empresa,
            [field]: value
        };
    }

    async handleBuscar() {
        const cnpjNormalizado = this.normalizarCnpj(this.cnpj);

        if (!this.isCnpjValido(cnpjNormalizado)) {
            this.showError('CNPJ inválido.');
            return;
        }

        try {
            this.isLoading = true;

            const resultado = await consultarCnpj({ cnpj: cnpjNormalizado });

            console.log('Resultado Apex:', JSON.stringify(resultado));

            if (!resultado) {
                throw new Error('A consulta retornou vazio.');
            }
            // Mapeamento explícito evita problemas com objetos proxy do retorno Apex
            this.empresa = {
                razaoSocial: resultado.razaoSocial || '',
                cnpj: this.formatarCnpj(resultado.cnpj || cnpjNormalizado),
                billingStreet: resultado.billingStreet || '',
                billingCity: resultado.billingCity || '',
                billingState: resultado.billingState || '',
                billingPostalCode: resultado.billingPostalCode || '',
                phone: resultado.phone || '',
                statusCadastral: resultado.statusCadastral || '',
                abertura: resultado.abertura || '',
                atividadePrincipal: resultado.atividadePrincipal || '',
                accountId: resultado.accountId || null,
                foundInSalesforce: resultado.foundInSalesforce || false,
                success: resultado.success || false,
                message: resultado.message || ''
            };

            if (!resultado.success) {
                this.showError(resultado.message || 'Erro ao consultar CNPJ.');
                return;
            }

            if (resultado.foundInSalesforce) {
                this.showSuccess('Empresa encontrada no Salesforce.');
            } else {
                this.showSuccess('Empresa encontrada na ReceitaWS.');
            }

        } catch (error) {
            console.error('Erro no handleBuscar:', error);
            const msg =
                error?.body?.message ||
                error?.message ||
                'Erro ao consultar CNPJ.';

            this.showError(msg);
        } finally {
            this.isLoading = false;
        }
    }

    async handleSalvar() {
        await this.salvarOuAtualizar('Conta salva com sucesso.');
    }

    async handleAtualizar() {
        await this.salvarOuAtualizar('Conta atualizada com sucesso.');
    }

    async salvarOuAtualizar(mensagemSucesso) {
        try {
            const cnpjNormalizado = this.normalizarCnpj(this.empresa.cnpj);

            if (!this.isCnpjValido(cnpjNormalizado)) {
                this.showError('CNPJ inválido para salvar.');
                return;
            }

            this.isLoading = true;

            const payload = {
                ...this.empresa,
                cnpj: cnpjNormalizado
            };

            await salvarConta({
                dadosEmpresaJson: JSON.stringify(payload)
            });

            this.showSuccess(mensagemSucesso);

            // Após salvar nova conta, limpa a tela para nova consulta
            if (!this.empresa.accountId) {
                this.limparCampos();
            }
        } catch (error) {
            console.error('Erro ao salvar:', error);
            const msg =
                error?.body?.message ||
                error?.message ||
                'Erro ao salvar a conta.';

            this.showError(msg);
        } finally {
            this.isLoading = false;
        }
    }

    handleLimpar() {
        this.limparCampos();
        this.showSuccess('Campos limpos.');
    }

    limparCampos() {
        this.cnpj = '';
        this.empresa = { ...EMPRESA_VAZIA };
    }

    showSuccess(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Sucesso',
                message,
                variant: 'success'
            })
        );
    }

    showError(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Erro',
                message,
                variant: 'error'
            })
        );
    }
}