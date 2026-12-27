#!/bin/bash
# Configuração da distribuição. Tudo aqui tem padrão que funciona;
# mude antes da primeira execução. Depois disso, use "--de ETAPA" para reaplicar.

# --- identidade -------------------------------------------------------------
NOME_DISTRO="OPC Linux"          # nome mostrado no GRUB e no login (sem acentos)
ID_DISTRO="opclinux"             # letras minúsculas, sem espaços
VERSAO_DISTRO="1.0"
ROTULO_ISO="OPCLINUX"            # até 16 caracteres: A-Z 0-9 _

# --- usuário e região ---------------------------------------------------------
USUARIO="opc"                    # usuário da sessão ao vivo (o instalador pede outro)
SENHA="opc123"                   # senha do usuário e do root na sessão ao vivo
MAQUINA="opclinux"
IDIOMA="pt_BR.UTF-8"
FUSO="America/Sao_Paulo"
TECLADO_CONSOLE="br-abnt2"       # nome em /usr/share/keymaps
FONTE_CONSOLE="eurlatgr"
TECLADO_X_LAYOUT="br"            # teclado no Xorg
TECLADO_X_MODELO="abnt2"

# --- acesso remoto --------------------------------------------------------------
# O servidor SSH inicia sozinho no sistema instalado e também na sessão ao vivo.
# Na sessão ao vivo quem estiver na mesma rede e souber a SENHA acima consegue entrar:
# troque a SENHA, ou use "nao" para a ISO iniciar com o SSH desligado.
SSH_NA_ISO="sim"

# --- compilação ---------------------------------------------------------------
TRABALHO="/var/tmp/opc-lfs"      # precisa ser disco local do Linux (ext4, xfs, btrfs)
NUCLEOS_MAX="auto"               # auto = todos os threads da VM
PACOTES_JUNTOS="auto"            # pacotes pequenos compilados ao mesmo tempo; auto = até 6; 1 = um por vez
OBRA_NA_RAM="sim"                # pacotes pequenos são compilados na memória, sem gastar o disco
MB_POR_TAREFA_PESADA=700         # limita GCC, LLVM e Mesa: 16 GB de RAM = 22 tarefas
TENTATIVAS=3                     # 1a: todos os threads; 2a: metade; 3a: um só (pesados: um quarto)
MINUTOS_SEM_SAIDA=90             # pacote mudo por mais que isso é tratado como travado
TESTES="nao"                     # "sim" roda os testes de GCC, glibc etc. (soma horas)
ENXUGAR="sim"                    # remove símbolos de depuração no fim
SWAP_GB="auto"                   # auto = cria 12 GB se a VM tiver menos de 15 GB de RAM; 0 = nunca
TESTAR_NO_QEMU="nao"             # "sim" = no fim, inicia, instala e confere a ISO no QEMU
ESPACO_MIN_GB=45                 # espaço livre exigido para começar do zero
DOWNLOADS_PARALELOS=6

# --- ISO ------------------------------------------------------------------------
SQUASH_NIVEL=15                  # zstd, de 1 (rápido) a 22 (menor)
