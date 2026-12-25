# Debian 13 OPC

Scripts que geram uma ISO baseada no Debian 13 (trixie). O sistema inicia em
modo texto, abre o XFCE quando você pede e se instala no disco pelo Calamares.

**Login:** `opc` / `opc123` (com `sudo`; a conta root fica bloqueada). A senha é
pública: troque-a com `passwd` depois de instalar.

## 1. Preparar a VM que constrói

Uma VM com **Debian 13 de 64 bits** no VirtualBox:

| Recurso | Valor |
|---|---|
| Memória | 8 GB |
| Processadores | 12 |
| Disco | 40 GB (20 GB livres, no mínimo) |
| Rede | NAT ou Bridge, com internet |

## 2. Gerar a ISO com o orquestrador

Leve esta pasta para dentro da VM. Pela pasta compartilhada (exige o Guest
Additions na VM): em *Dispositivos → Pastas Compartilhadas*, aponte para
`C:\Projetos\Claude\debian2`, com o nome `debian2` e montagem automática.
Na VM:

```bash
su -
bash /media/sf_debian2/orquestrador.sh
```

Rodando assim, a ISO aparece direto no Windows, em `saida\debian13-opc-amd64.iso`.
Também funciona de uma cópia da pasta no disco da VM. Sem ser root, o
orquestrador pede a senha do `sudo` ou do root.

| Etapa | O que faz |
|---|---|
| `ferramentas` | Instala as ferramentas de construção na VM |
| `additions` | Baixa o Guest Additions e verifica o SHA256 |
| `iso` | Constrói o sistema e a ISO (a mais demorada) |
| `entrega` | Copia a ISO para `saida`, com o SHA256 |
| `conferencia` | Confere se cada requisito está dentro da ISO |

| Comando | O que faz |
|---|---|
| `bash orquestrador.sh` | Executa as etapas que faltam |
| `bash orquestrador.sh --lista` | Mostra o andamento |
| `bash orquestrador.sh --de iso` | Refaz a partir de uma etapa |
| `bash orquestrador.sh --limpar` | Apaga a pasta de trabalho |

Se algo falhar, rode de novo: ele continua da etapa que parou. Se você mudar o
`config.sh` ou algo em `sistema/`, a ISO é reconstruída. Para só incluir as
atualizações mais recentes do Debian, use `--de iso`.

O trabalho pesado é feito em `/var/tmp/debian13-opc`, no disco da VM, onde fica
também o `construcao.log`.

## 3. Menu do GRUB na ISO

| Entrada | O que faz |
|---|---|
| Modo texto (padrão) | Tela de login no console |
| Modo gráfico (XFCE) | Tela de login gráfica e, depois, o XFCE |
| Instalar no disco (Calamares) | Tela de login gráfica e, depois, o instalador |
| Modo de segurança | Texto, sem o driver de vídeo |

Todas as entradas pedem usuário e senha (`opc` / `opc123`), e o sistema
instalado também. Não há entrada automática.

Funciona em BIOS e UEFI.

## 4. Comandos no modo texto

| Comando | O que faz |
|---|---|
| `grafico` | Abre o XFCE |
| `texto` | Encerra o XFCE e volta ao console |
| `instalar` | Abre o Calamares (só na ISO) |
| `nmtui` | Configura a rede e o Wi-Fi |

## 5. Instalar

O Calamares pergunta idioma, teclado e disco. **Não pede usuário nem senha**: o
sistema instalado já vem com `opc` / `opc123`. O disco precisa de 15 GB. O Wi-Fi
configurado na ISO vai junto.

O sistema instalado também inicia em modo texto, e o GRUB dele tem uma entrada
"modo gráfico (XFCE)". Para iniciar sempre no gráfico:

```bash
sudo systemctl set-default graphical.target
```

## 6. Usar no VirtualBox

Crie a VM com controladora gráfica **VMSVGA** e 128 MB de vídeo. O Guest
Additions já vem instalado: tela ajustável, área de transferência e pastas
compartilhadas (em `/media/sf_NOME`) funcionam sem instalar nada. A área de
transferência precisa ser ligada em *Dispositivos*.

O VirtualBox não expõe a RX 580 à VM: o vídeo lá é virtual. O Wi-Fi também não
aparece, a menos que você conecte um adaptador USB pelo menu *Dispositivos → USB*.

## 7. Usar no computador real (RX 580 e Wi-Fi)

Grave a ISO com o Rufus (modo *Imagem DD*) ou o balenaEtcher. Para conferir:

```bash
verificar-rx580              # driver, 8 GB de vídeo, temperatura, Vulkan e VA-API
nvtop                        # uso da placa e da memória em tempo real
nmcli device wifi list       # redes Wi-Fi encontradas
```

A RX 580 usa o driver `amdgpu`, que vem no kernel; não instale o driver do site
da AMD. Se a tela ficar preta, inicie pelo "Modo de segurança" no GRUB da ISO.

Os serviços do VirtualBox não iniciam fora de uma VM.

## 8. Acesso por SSH

O `openssh-server` inicia junto com o sistema, na ISO e depois de instalado. O
usuário `opc` entra com senha; o root não entra por SSH.

```bash
ip -br address               # no Debian OPC: mostra o IP
ssh opc@IP                   # no outro computador
```

**Troque a senha com `passwd` antes de usar em uma rede que não seja só sua**:
`opc123` está escrita nestes scripts. Para desligar o SSH:
`sudo systemctl disable --now ssh`.

Em uma VM com rede NAT, crie em *Rede → Redirecionamento de Portas* uma regra
TCP: IP do hospedeiro 127.0.0.1, porta 2222, porta do convidado 22. No Windows:
`ssh -p 2222 opc@127.0.0.1`. Com rede em Bridge, use direto o IP da VM.

## Arquivos

| Arquivo | Função |
|---|---|
| `config.sh` | Usuário, senha, teclado, idioma, versão do Guest Additions |
| `orquestrador.sh` | Executa todas as etapas e gera a ISO |
| `sistema/pacotes/` | Listas de pacotes |
| `sistema/grub/` | Menu do GRUB da ISO |
| `sistema/hooks/` | Passos executados dentro da imagem |
| `sistema/arquivos/` | Arquivos copiados para o sistema (inclui o Calamares) |

Ao atualizar o VirtualBox no Windows, mude `VBOX_VERSAO` e `VBOX_SHA256` em
`config.sh`. O hash está em
`https://download.virtualbox.org/virtualbox/VERSÃO/SHA256SUMS`.
