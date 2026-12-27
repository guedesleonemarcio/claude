# OPC Linux

Distribuição feita do zero, compilada do código-fonte a partir do
[Linux From Scratch 13.1 (systemd)](https://www.linuxfromscratch.org/lfs/view/13.1-systemd/)
e do [BLFS 13.1](https://www.linuxfromscratch.org/blfs/view/13.1-systemd/).

- Inicia em **modo texto**. O XFCE abre com o comando `grafico`.
- Teclado (ABNT2), mouse (inclusive no console), rede com fio e Wi-Fi, com atenção especial aos
  adaptadores USB da TP-Link.
- Firefox ESR em português, Bluetooth (BlueZ e Blueman) e som pelo PipeWire.
- Servidor SSH (OpenSSH 10.6p2), que inicia sozinho na ISO e no sistema instalado.
- Radeon RX 580: driver `amdgpu`, firmware Polaris, Mesa (OpenGL radeonsi e Vulkan RADV).
- ISO com GRUB para BIOS e UEFI, de DVD ou pendrive, com opções de instalação. Preparada para o
  Oracle VirtualBox.
- Kernel 7.3.11, GCC 16.2, glibc 2.44, systemd 261, Xorg 21.1, XFCE 4.20.

## O que já foi verificado e o que falta

Testei no QEMU com uma **ISO de ensaio**: o menu, o `init`, os comandos e o instalador deste projeto sobre
um sistema Debian 13 pronto. Ela prova os scripts da ISO, não os pacotes compilados do zero.

| Já funcionou | Só a sua VM pode confirmar |
|---|---|
| Sintaxe de todos os scripts e shellcheck | A compilação completa dos 349 pacotes |
| As 328 fontes baixadas e conferidas pelo orquestrador no Debian 13 | A ISO final, com os pacotes compilados |
| Opções do kernel contra o Kconfig real do 7.3.11 | O kernel 7.3.11 iniciando |
| Parada, retomada e pacotes em paralelo, com `unshare` e `chroot` reais | O início em UEFI pelo disco instalado |
| 14 receitas reais compiladas: `binutils` inicial, 7 ferramentas e 6 do Xorg | O VirtualBox |
| ISO de ensaio em BIOS e UEFI: menu, SSH, rede, `sudo` e PipeWire | |
| XFCE aberto pelo comando `grafico` | |
| Instalação em disco vazio e início por ele em BIOS | |

As 7 ferramentas usaram o compilador do Debian, e não o cruzado do projeto.

A RX 580 só pode ser testada no computador real. Wi-Fi e Bluetooth USB funcionam na VM se você
repassar o adaptador (veja "Wi-Fi USB da TP-Link").

**A distribuição ainda não foi compilada inteira.** É possível que algum pacote falhe na primeira vez. O orquestrador
para nele, mostra o motivo e continua do mesmo ponto depois do conserto.

## A VM

- Debian 13 (ou 12) de 64 bits, com internet. O kernel da VM pode ser outro, como o 7.3.8: ele não
  entra na distribuição.
- Pelo menos 45 GB livres em `/var/tmp` (recomendo um disco de 80 GB).
- 24 threads e 16 GB de RAM ou mais. Com menos de 15 GB também funciona, mais devagar: o orquestrador
  reduz os threads dos pacotes pesados e cria 12 GB de swap temporária.
- No VirtualBox, o VT-x/AMD-V aninhado não é necessário. O teste final no QEMU não o usa ali, porque ele
  pode travar a VM inteira ("Guru Meditation").
- Rede em ponte (Bridge) pelo Wi-Fi USB serve: se a conexão cair, o download continua do ponto em que
  parou. Não passe o adaptador USB para a VM durante a compilação.

A pasta do projeto pode ficar em uma pasta compartilhada; a compilação acontece em
`/var/tmp/opc-lfs`, no disco da VM.

## Compilar

```bash
cd "Linux From Scratch"
bash orquestrador.sh --validar      # confere os scripts em segundos
bash orquestrador.sh --fundo        # compila em segundo plano
bash orquestrador.sh --acompanhar   # mostra o andamento (Ctrl+C só sai da tela)
```

O `--fundo` pede a senha (do `sudo` ou do root) e só responde "A compilação começou" depois de
conferir. Se ele mostrar um erro, o `--acompanhar` não terá o que mostrar.

A última linha do `--acompanhar` muda o tempo todo e mostra as porcentagens:

```text
[241/332] Total 47% | grafico 38% | 0570-llvm 64% | 12m03s, -j10
```

São, na ordem: a compilação inteira, a etapa e o pacote atual. O `~` antes do número indica uma
estimativa pelo tempo, usada nos pacotes que não informam o próprio progresso (GCC e glibc, por
exemplo): ela pode andar devagar ou parar perto de 99%. `--estado` mostra a porcentagem de cada etapa.

Sem `--fundo`, roda na própria tela. São várias horas de compilação.

### O que deixa a compilação mais rápida

- **Vários pacotes ao mesmo tempo:** até 6 pequenos juntos nas etapas `cruzado`, `suporte`, `grafico` e
  `xfce`. O `dependencias.txt` diz quem espera quem. Se um falhar assim, é refeito sozinho, na ordem do
  livro. O andamento mostra todos: `[190/349] Total 58% | grafico 41% | libXt ~60% libXmu ~20%`.
- **Trabalho na memória:** os pacotes pequenos são compilados na RAM, sem gastar o disco.
- **Todos os threads nos pesados:** GCC, LLVM e Mesa usam 700 MB por thread; com 16 GB, 22 threads.
- **Menos trabalho jogado fora:** sem símbolos de depuração, e o mesmo erro duas vezes seguidas para a
  compilação em vez de insistir uma terceira.
- **Conferência antes:** os scripts são validados e tudo é baixado antes de compilar o primeiro pacote.

Para mudar: `PACOTES_JUNTOS`, `OBRA_NA_RAM` e `MB_POR_TAREFA_PESADA` em `config.sh`. Se faltar memória,
aumente o último.

Se a pasta veio do Windows e aparecer erro com `\r`:

```bash
find . -name '*.sh' -exec sed -i 's/\r$//' {} +
```

Se você já tinha começado a compilar com uma versão anterior destes scripts, rode uma vez
`bash orquestrador.sh --de kernel`: ele compila só os pacotes novos e refaz o kernel, a configuração
e a ISO.

## Se parar

```bash
bash orquestrador.sh
```

O mesmo comando continua do pacote em que parou, também depois de queda de energia ou reinício da VM.
Antes de desistir de um pacote, ele tenta até três vezes, com menos threads a cada vez.
Falta de rede, disco cheio, falta de memória e pacote travado são identificados na mensagem.

| Comando | Para que serve |
|---|---|
| `--estado` | a porcentagem de cada etapa e do total |
| `--parar` | interrompe sem perder o que já foi feito |
| `--refazer mesa` | refaz um pacote e a ISO |
| `--pular PACOTE` | segue sem ele |
| `--de sistema` | refaz a partir de uma etapa (use depois de mudar `config.sh`) |
| `--entrar` | abre um terminal dentro do sistema em construção |
| `--limpar` | apaga a área de trabalho |

Para consertar um pacote, edite `receitas/ETAPA/NÚMERO-NOME.sh` e rode de novo.

## Resultado, em `saida/`

| Arquivo | Conteúdo |
|---|---|
| `opclinux-1.0-amd64.iso` | a ISO, com `.sha256` ao lado |
| `compilacao.log` | **log completo da compilação**, pacote por pacote |
| `resumo.tsv` | data, resultado, tempo e tentativas de cada pacote |
| `painel.log` | andamento resumido |

Durante a compilação os logs ficam em `/var/tmp/opc-lfs/logs`, um por pacote; os da tabela são
copiados para `saida/` quando ela termina ou para.

## Testar a ISO

```bash
bash orquestrador.sh --testar-iso
```

Esse teste é opcional e **não roda sozinho**. Para rodar no fim de cada compilação, use
`TESTAR_NO_QEMU="sim"` no `config.sh`. No VirtualBox ele é mais lento, porque não usa o VT-x aninhado. O teste:

1. inicia a ISO pelo menu do GRUB, em BIOS, e entra por SSH;
2. confere serviços, rede, som e `sudo`, e abre o XFCE com o comando `grafico`;
3. instala em um disco virtual vazio e inicia o sistema instalado;
4. repete o início em UEFI, pela ISO e pelo disco.

O resultado fica em `saida/teste-qemu.log`, com fotos da tela em `saida/teste-*.png`. Uma falha aqui não
apaga a ISO. `--testar-iso rapido` faz só os passos 1 e 2.

### No Oracle VirtualBox

Copie a ISO de `saida/` para o computador e crie uma VM nova:

| Ajuste | Valor |
|---|---|
| Tipo e versão | Linux, Other Linux (64-bit) |
| Memória e processadores | 4096 MB e 2 ou mais |
| Disco | 20 GB ou mais, em SATA |
| Tela | controladora **VMSVGA**, 128 MB, aceleração 3D **desligada** |
| Rede | NAT (ou Bridge, para entrar por SSH de outro computador) |
| Áudio | ligado, com saída habilitada |
| EFI | desligado ou ligado: a ISO inicia dos dois jeitos |

Coloque a ISO no leitor óptico e inicie. Depois de instalar, **retire a ISO**, senão a VM abre o menu
dela de novo. Se a tela ficar preta, escolha no GRUB "Seguranca de video (nomodeset)".

Os "Adicionais para Convidado" não estão incluídos: não há área de transferência compartilhada nem
ajuste automático da janela; mude a resolução em Configurações > Tela, no XFCE.

Com NAT, para entrar por SSH, crie um redirecionamento da porta 2222 do computador para a 22 da VM e
use `ssh -p 2222 usuario@127.0.0.1`.

Menu do GRUB:

- testar sem instalar;
- **Instalar no computador**: disco inteiro, partição existente (dual boot), ou os mesmos com segurança de vídeo;
- copiar para a memória, segurança de vídeo, console serial;
- iniciar pelo disco rígido, configuração UEFI, reiniciar, desligar.

O instalador só grava depois que você digita `APAGAR`. Para instalar sem perguntas (**apaga o disco
indicado**; a senha é a linha digitada):

```bash
sudo instalar auto /dev/sdX USUARIO COMPUTADOR
```

## Usar

Na ISO o usuário é `opc`, senha `opc123` (também do root). O instalador pede usuário e senha novos.

| Comando | O que faz |
|---|---|
| `grafico` | abre o XFCE |
| `texto` | fecha o XFCE e volta ao console |
| `nmtui` | escolhe a rede Wi-Fi |
| `verificar-rx580` | testa placa, driver, firmware e OpenGL |
| `wpctl status` | mostra as saídas e entradas de som |
| `wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%` | volume (no XFCE, use o ícone do painel) |
| `bluetoothctl` | liga, procura e pareia aparelhos Bluetooth |
| `sudo atualizar-firefox` | troca o Firefox pela versão ESR mais nova |
| `sudo instalar` | abre o instalador a partir da ISO |

### Firefox, som e Bluetooth

- O **Firefox** é o programa pronto da Mozilla, com o hash conferido. Ele não se atualiza sozinho: rode
  `sudo atualizar-firefox` de vez em quando, pois as versões novas corrigem falhas de segurança.
- O **som** passa pelo PipeWire, inclusive o dos programas feitos para PulseAudio e ALSA.
- **Bluetooth** no XFCE: ícone na bandeja ou menu > Gerenciador Bluetooth. No modo texto:
  `bluetoothctl`, depois `power on`, `scan on`, `pair ENDEREÇO` e `connect ENDEREÇO`.
- Fones usam os codecs SBC, SBC-XQ e Opus. AAC, aptX e LDAC não estão incluídos.

### Wi-Fi USB da TP-Link

Conecte o adaptador, espere uns 10 segundos e rode `nmtui`. Os drivers e firmwares já vão na ISO:

| Família | Exemplos (a TP-Link muda o chip conforme a versão) |
|---|---|
| Wi-Fi 4 | TL-WN722N, WN725N, WN727N, WN821N, WN823N |
| Wi-Fi 5 | Archer T2U, T3U, T4U, T9UH, nas versões Nano, Plus e outras |
| Wi-Fi 6 | Archer TX10U, TX20U, TX20U Plus |

Se não aparecer nenhuma rede, veja o que o sistema enxergou:

```bash
lsusb
ip -br link
sudo dmesg | grep -iE 'rtw|rtl|mt76|ath9k|firmware'
```

O código no formato `2357:0120` que o `lsusb` mostra identifica o chip.

Para testar no VirtualBox: em Configurações > USB, escolha o controlador USB 3.0 (xHCI) e adicione um
filtro para o adaptador; ou, com a VM ligada, use Dispositivos > USB. O Windows perde o adaptador
enquanto a VM o usa. Se ele sumir logo depois de conectado, trocou do modo "CD de drivers" para o modo
Wi-Fi: selecione-o de novo no mesmo menu.

### SSH

O servidor inicia sozinho, na ISO e no sistema instalado. Descubra o IP com `ip -br addr` e, de outro computador:

```bash
ssh usuario@IP
```

- O root não entra por SSH: use o seu usuário e `sudo`.
- Não há firewall: qualquer computador da rede alcança a porta 22. Use uma senha forte ou só chaves:
  rode `ssh-copy-id usuario@IP` no outro computador, coloque `PasswordAuthentication no` em
  `/etc/ssh/sshd_config.d/chaves.conf` e rode `sudo systemctl reload sshd`.
- Para desligar: `sudo systemctl disable --now sshd`.
- Na **sessão ao vivo** entre com `opc` e a senha `opc123`. Quem estiver na mesma rede e souber essa
  senha também entra, com `sudo`: mude `SENHA` em `config.sh` antes de compilar, ou troque na hora com
  `passwd`. Para a ISO iniciar com o SSH desligado, use `SSH_NA_ISO="nao"`.
- Cada computador cria as próprias chaves; nenhuma vai dentro da ISO.

O XFCE continua abrindo só no console do computador, não pela conexão SSH.

## O que ficou de fora

- Adicionais para Convidado do VirtualBox.
- Montagem automática de pendrive e lixeira no Thunar (gvfs e udisks2).
- Driver NVIDIA: a placa funciona só com vídeo básico.
- Secure Boot: precisa estar desligado.
- Gerenciador de pacotes: como no LFS, programas novos são compilados.

Só dois programas são usados já compilados, nas versões oficiais: o Rust, que constrói o `librsvg` e
não vai para a ISO, e o Firefox.

## Pastas

```
config.sh          nome, usuário, teclado, fuso, threads, memória
orquestrador.sh    etapas, novas tentativas, retomada e logs
validar.sh         confere os scripts; com --urls, também os downloads
fontes.txt         hash, endereço e espelho de cada pacote
dependencias.txt   quais pacotes podem ser compilados ao mesmo tempo
receitas/          um script por pacote, na ordem de compilação
sistema/           configuração, comandos, instalador e início da ISO
iso/               menu do GRUB, montagem, conferência e teste da ISO
lib/               execução isolada de cada pacote e downloads
```

Quatorze arquivos pequenos (onze correções, `make-ca`, `dejavu-fonts` e o `Cargo.lock` do cargo-c) não têm
hash publicado. O valor em `fontes.txt` foi calculado no download feito em dezembro de 2026.
