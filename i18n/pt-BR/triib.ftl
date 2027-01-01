# triib's interface text in Brazilian Portuguese. The source is
# i18n/en/triib.ftl; term choices are in docs/glossary/pt-BR.md.

## Language

language-name = Português (Brasil)

## Common

common-close = Fechar
common-more = Mais
common-keep-toolbar-shown = Manter a barra de ferramentas visível
common-auto-hide-toolbar = Ocultar a barra de ferramentas automaticamente

## Settings

settings-title = Configurações
settings-general = Geral
settings-appearance = Aparência
settings-language = Idioma
settings-language-system = Padrão do sistema: { $language }
settings-language-note = Os campos de texto usam o idioma de entrada do sistema.
settings-appearance-system = Sistema
settings-appearance-light = Claro
settings-appearance-dark = Escuro
settings-colors = Cores
settings-system-accent = Usar a cor de destaque do sistema
settings-accent-picked = As cores do triib partem da cor abaixo.
settings-accent-omarchy = Do tema do Omarchy, { $theme }.
settings-accent-desktop = Da cor de destaque da área de trabalho.
settings-accent-none = A área de trabalho não tem cor de destaque, então é usada a cor abaixo.
settings-motion = Movimento
settings-animations = Animações
settings-animations-note = Efeitos de mola e deslizamento quando algo muda.
settings-animations-reduced = A área de trabalho pede movimento reduzido, então o triib fica parado.
settings-outside-control = Controle externo
settings-allow-outside-control = Permitir controle externo
settings-allow-outside-control-note = Agentes como o Claude Code podem ver e alterar sua rede AVB, por meio do triib --mcp. O triib pergunta antes de cada novo agente.
settings-allowed-agents = Permitidos: { $agents }
settings-forget-agents = Esquecer
settings-phones = Celulares e tablets
settings-allow-phones = Permitir celulares e tablets
settings-allow-phones-note = O app triib em um celular ou tablet pode encontrar este computador na sua rede e, por meio dele, ver e alterar sua rede AVB. Cada aparelho é pareado uma única vez.
settings-phones-port = Se um celular não conseguir acessar o triib, libere a porta TCP { $port } no firewall deste computador.
settings-phones-failed = Os celulares não conseguem acessar o triib: { $error }
settings-phone-remove = Remover
update-restarts-entities = A atualização também reinicia as entidades AVB deste computador, e os fluxos delas param por um instante.
update-held-firmware = Um dispositivo está recebendo firmware novo. Atualize quando terminar.
settings-storage = Armazenamento
settings-storage-presets = Pasta de presets
settings-storage-apply = Aplicar
settings-storage-choose = Escolher…
settings-storage-note = Os presets já guardados em um local antigo continuam lá; mova-os para continuar usando. Os ajustes do triib são salvos em { $file }.
dialog-choose-presets = Escolha a pasta de presets
settings-full-path = Use um caminho completo, como ~/Documents/triib.
settings-folder-missing = A pasta { $path } não existe. Crie-a primeiro ou escolha outra.
settings-path-is-file = { $path } é um arquivo, não uma pasta.
settings-cannot-write = O triib não consegue gravar em { $path }: { $error }.
app-file-dialog-failed = Não foi possível mostrar o diálogo de arquivos: { $error }
agent-prompt-title = Permitir que { $agent } controle o triib?
agent-prompt-body = { $agent } pede para usar o controle externo do triib: ver as entidades da sua rede e alterá-las, conectando fluxos e definindo formatos, relógios e nomes. Você pode desativar o controle externo em Configurações.
agent-prompt-allow = Permitir
agent-prompt-deny = Não permitir

phone-prompt-title = Parear { $phone } com o triib?
phone-prompt-body = { $phone } mostra { $digits }. Pareie somente se os dígitos forem iguais. Depois disso, ele poderá ver sua rede AVB e conectar fluxos. Você pode removê-lo em Configurações.
phone-prompt-allow = Parear

common-cancel = Cancelar
common-save = Salvar
common-not-set = Não definido
common-unnamed = Sem nome
common-none = Nenhum
common-mac-address = Endereço MAC
common-list-separator = {", "}

## Network interfaces

interface-up = ativa
interface-link-down = link inativo
interface-wireless = sem fio
interface-hardware-clock = relógio de hardware
interface-hardware-clock-named = relógio de hardware { $clock }
interface-virtual = virtual

## Toolbar

toolbar-choose-interface = Escolher uma interface
toolbar-interface = Interface de rede
toolbar-filter-interfaces = Filtrar interfaces
toolbar-hide-virtual = Ocultar interfaces virtuais
toolbar-hide-wireless = Ocultar interfaces sem fio
toolbar-hide-unclocked = Ocultar interfaces sem relógio de hardware
toolbar-connections = Conexões
toolbar-network = Rede
toolbar-entities = Entidades
toolbar-rediscover = Pedir a todas as entidades que se anunciem
toolbar-rescan = Limpar e escanear novamente todas as entidades
toolbar-search = Pesquisar entidades e fluxos
toolbar-presets = Presets
toolbar-log = Log
toolbar-inspector = Inspetor
toolbar-settings = Configurações
toolbar-close-window = Fechar janela

## The macOS menu bar, named as in macOS's own apps

menu-about = Sobre o triib
menu-settings = Ajustes…
menu-services = Serviços
menu-hide = Ocultar triib
menu-hide-others = Ocultar Outros
menu-show-all = Mostrar Tudo
menu-quit = Encerrar triib
menu-file = Arquivo
menu-presets = Presets…
menu-close-window = Fechar Janela
menu-edit = Editar
menu-cut = Recortar
menu-copy = Copiar
menu-paste = Colar
menu-select-all = Selecionar Tudo
menu-view = Visualizar
menu-full-screen = Entrar em Tela Cheia
menu-window = Janela
menu-minimize = Minimizar
menu-zoom = Zoom
menu-bring-all-to-front = Trazer Todas para a Frente
menu-help = Ajuda
menu-website = Site do triib
menu-release-notes = Notas da Versão

## The network's state, in place of a view

state-no-interface = Sem interface
state-no-interface-note = Escolha a interface da rede AVB para descobrir entidades.
state-starting = Iniciando
state-starting-note = Abrindo { $interface }.
state-listening = Escutando
state-listening-note = As entidades em { $interface } aparecem aqui à medida que se anunciam.
state-permission-needed = Permissão necessária
state-npcap-needed = Npcap necessário
state-get-npcap = Obter o Npcap
state-copy-command = Copiar o comando
state-permission-watch = O triib continua sozinho assim que o comando for executado.
state-cannot-use = Não é possível usar { $interface }
state-try-again = Tentar novamente

## Entity list

entities-none-yet = Nenhuma entidade ainda
entities-none-yet-note = Todas as entidades da rede, com suas funções, classes SR e relógio.
entities-filter = Filtrar entidades
entities-hide-others = Ocultar entidades de outros dispositivos
entities-hide-controllers = Ocultar controladores
entities-hide-other-domains = Ocultar entidades fora do domínio de relógio deste computador
entities-hidden = { $count ->
    [0] { $count } entidades ocultas
    [one] { $count } entidade oculta
    [many] { $count } entidades ocultas
   *[other] { $count } entidades ocultas
}

## Inspector

inspector-title = Inspetor
inspector-entity = Entidade
inspector-streams = Fluxos
inspector-controls = Controles
inspector-diagnostics = Diagnóstico
inspector-descriptors = Descritores
inspector-select = Selecione uma entidade para ver seus detalhes.
inspector-offline = { $entity } está offline.
inspector-heard = Ele não se anuncia: o triib o ouviu nos comandos que enviou e o mantém na lista até passarem 5 minutos sem nenhum.
inspector-rename = Renomear
inspector-name = Nome
inspector-identify = Identificar
inspector-model-not-read = O modelo de entidade não foi lido.
inspector-no-streams = Sem fluxos.
inspector-no-controls = Nenhum controle para mostrar.
inspector-no-diagnostics = Nenhuma interface ou contador informado.
inspector-reading = Lendo descritores, { $count } até agora.
inspector-read-failed = Não foi possível ler o modelo de entidade: { $reason }.

entity-section = Entidade
entity-name = Nome
entity-triib-controller = Controlador triib
entity-triib-on = triib em { $host }
entity-triib-here = triib neste computador
entity-controller-on = Controlador em { $host }
entity-controller-here = Controlador neste computador
entity-controller-at = Controlador em { $mac }
entity-group = Grupo
entity-product = Produto
entity-firmware = Firmware
entity-serial-number = Número de série
entity-configuration = Configuração
entity-configuration-of = { $name } ({ $number } de { $count })
entity-configuration-holds = { $inputs } entradas, { $outputs } saídas, fluxos de { $channels } canais
entity-configuration-holds-mixed = { $inputs } entradas, { $outputs } saídas
entity-configuration-numbered = Configuração { $number }
entity-milan = Milan
entity-media-clock = Relógio de mídia
entity-clock-domain = Domínio de relógio
entity-sampling-rate = Taxa de amostragem
clock-source-numbered = Fonte { $index }
rate-pull = pull { $pull }

stream-format = Formato
stream-picture-size = Tamanho da imagem
stream-id = ID do fluxo
stream-destination = Destino
stream-max-transit = Tempo de trânsito máx.
stream-listeners = Ouvintes
stream-listener-gone = { $entity } entrada { $input }, offline
stream-disconnect-listener = Desconectar
stream-preview = Visualizar
preview-stop = Parar
preview-waiting = Aguardando imagens
preview-counts = Imagens { $pictures }, quadros perdidos { $lost }, atrasadas { $late }
preview-failed = Sem visualização: { $reason }

avb-interfaces = Interfaces AVB
avb-interface = Interface
avb-interface-clock-identity = Identidade do relógio
avb-interface-grandmaster = Grandmaster
avb-interface-grandmaster-domain = { $grandmaster }, domínio { $domain }
avb-interface-peer-delay = Peer delay
avb-interface-running = Em execução
avb-interface-none-reported = Nenhum informado
avb-interface-path = Caminho
avb-interface-own-grandmaster = É o próprio grandmaster
avb-interface-hops = { $count ->
    [one] A { $count } salto do grandmaster
    [many] A { $count } saltos do grandmaster
   *[other] A { $count } saltos do grandmaster
}
avb-interface-link-up = Link ativo
avb-interface-link-down = Link inativo
avb-interface-grandmaster-changes = Mudanças de grandmaster
avb-interface-frames-sent = Quadros enviados
avb-interface-frames-received = Quadros recebidos
avb-interface-crc-errors = Erros de CRC

tree-firmware = Firmware { $version }
tree-descriptor-types = { $count ->
    [0] { $count } tipos de descritor
    [one] { $count } tipo de descritor
    [many] { $count } tipos de descritor
   *[other] { $count } tipos de descritor
}
tree-clock = Relógio
tree-clock-source-from = { $kind }, de { $location } { $index }
tree-clock-domain-using = Usa { $source }
tree-clusters = { $count ->
    [0] { $count } clusters
    [one] { $count } cluster
    [many] { $count } clusters
   *[other] { $count } clusters
}
tree-maps = { $count ->
    [0] { $count } mapas
    [one] { $count } mapa
    [many] { $count } mapas
   *[other] { $count } mapas
}

advert-not-advertised = Não anunciado
advert-identity = Identidade
advert-entity-id = ID da entidade
advert-entity-model = Modelo de entidade
advert-roles = Funções
advert-talker = Talker
advert-listener = Listener
advert-clock = Relógio
advert-gptp-domain = Domínio gPTP
advert-sr-classes = Classes SR
advert-indexes = Índices do modelo de entidade
advert-identify-control = Controle de identificação
advert-avb-interface = Interface AVB
advert-advertising = Anúncio
advert-valid-time = Tempo de validade
advert-available-index = Índice de disponibilidade
advert-association = Associação
advert-capabilities = Capacidades

## Status bar

status-entities = { $count ->
    [0] { $count } entidades
    [one] { $count } entidade
    [many] { $count } entidades
   *[other] { $count } entidades
}
status-not-discovering = Descoberta inativa
status-discovering = Descobrindo
status-discovering-as = Descobrindo como { $controller }
status-stopped = Parado por um erro
status-alarm = Alarme
status-alarm-of = { $entity }: { $alarm }
status-alarm-more = { $alarm } e mais { $count }

## Descriptions of entities, shared by the views

role-talker = talker { $count }
role-listener = listener { $count }
role-controller = controlador
role-none = sem funções
classes-a-and-b = A e B
clock-no-gptp = Sem gPTP

read-not-read = Não lido
read-reading = Lendo, { $count } até agora
read-ready-unreadable = { $count ->
    [0] Pronto, { $count } ilegíveis
    [one] Pronto, { $count } ilegível
    [many] Pronto, { $count } ilegíveis
   *[other] Pronto, { $count } ilegíveis
}
read-ready-cached = Pronto, do cache
read-ready = Pronto
read-failed = Falhou: { $reason }

milan-no = Não
milan-before-1-3 = anterior à 1.3
milan-certified = { $version }, certificado { $certification }
milan-not-certified = { $version }, não certificado

outcome-status = status { $status }
outcome-no-response = sem resposta
outcome-not-possible = não é possível
outcome-connect = Não foi possível conectar { $talker } a { $listener }: { $reason }.
outcome-disconnect = Não foi possível desconectar { $listener }: { $reason }.
outcome-disconnect-listener = Não foi possível desconectar { $listener } de { $talker }: { $reason }.
outcome-identify = Não foi possível identificar { $entity }: { $reason }.
outcome-rename = Não foi possível renomear { $what } para “{ $name }”: { $reason }.
outcome-rename-group = Não foi possível renomear o grupo de { $entity } para “{ $name }”: { $reason }.
outcome-format-streaming = Não foi possível alterar o formato de { $stream }: ele está transmitindo. Desconecte-o primeiro.
outcome-format = Não foi possível alterar o formato de { $stream }: { $reason }.
outcome-picture-size-streaming = Não foi possível alterar o tamanho da imagem de { $stream }: ele está transmitindo. Desconecte-o primeiro.
outcome-picture-size = Não foi possível alterar o tamanho da imagem de { $stream }: { $reason }.
outcome-max-transit-time = Não foi possível alterar o tempo de trânsito máx. de { $stream }: { $reason }.
outcome-max-transit-time-streaming = Não foi possível alterar o tempo de trânsito máx. de { $stream }: ele está transmitindo. Desconecte-o primeiro.
outcome-sampling-rate = Não foi possível alterar a taxa de amostragem de { $entity }: { $reason }.
outcome-clock-source = Não foi possível alterar a fonte de relógio de { $entity }: { $reason }.
outcome-configuration = Não foi possível alterar a configuração de { $entity }: { $reason }.
outcome-configuration-streaming = { $entity } mantém a configuração enquanto seus fluxos estão ativos: desconecte-os primeiro.
outcome-map = Não foi possível mapear o canal em { $entity }: { $reason }.
outcome-unmap = Não foi possível remover o mapeamento do canal em { $entity }: { $reason }.
outcome-control = Não foi possível ajustar “{ $control }” em { $entity }: { $reason }.
outcome-control-numbered = Não foi possível ajustar o controle { $index } em { $entity }: { $reason }.

stream-not-connected = Sem conexão
stream-from = De { $stream }
stream-from-receiving = De { $stream }, recebendo
stream-from-waiting = De { $stream }, aguardando o talker
stream-from-failed = De { $stream }, a reserva do talker falhou: { $reason }
stream-sending-to = Enviando para { $destination }

failure-no-response = não respondeu
failure-refused = recusou com { $status }
failure-malformed = não foi possível decodificar a resposta
failure-on-this-computer = roda neste computador; leia-a de outro

msrp-failure-1 = largura de banda insuficiente
msrp-failure-2 = recursos insuficientes no switch
msrp-failure-3 = largura de banda insuficiente para a classe de tráfego
msrp-failure-4 = ID de fluxo em uso por outro talker
msrp-failure-5 = endereço de destino já em uso
msrp-failure-6 = substituído por um fluxo de rank superior
msrp-failure-7 = a latência informada mudou
msrp-failure-8 = a porta de saída não é compatível com AVB
msrp-failure-9 = use outro endereço de destino
msrp-failure-10 = sem recursos MSRP
msrp-failure-11 = sem recursos MMRP
msrp-failure-12 = não é possível armazenar o endereço de destino
msrp-failure-13 = a prioridade não é de uma classe SR
msrp-failure-14 = quadros grandes demais para o meio
msrp-failure-15 = limite de fan-in da porta atingido
msrp-failure-16 = o primeiro valor mudou para um fluxo registrado
msrp-failure-17 = VLAN bloqueada na porta de saída
msrp-failure-18 = tags VLAN desativadas na porta de saída
msrp-failure-19 = a prioridade da classe SR não coincide
msrp-failure-unknown = motivo desconhecido
msrp-failure-at = { $reason }, no switch { $bridge }

## Entity list columns

column-vendor = Fabricante
column-entity-image = Imagem da entidade
column-vendor-image = Imagem do fabricante
column-model = Modelo
column-state = Estado
column-entity-model-id = ID do modelo de entidade
column-talker-streams = Fluxos de talker
column-listener-streams = Fluxos de listener
column-avb-lite = AVB Lite
column-egress = Tráfego de saída
column-wireless = Sem fio

## Settings file

settings-no-place = Não há onde guardar as configurações: a pasta pessoal é desconhecida.
settings-unusable = Não foi possível usar { $path }: { $error }.
settings-unsaved = Não foi possível salvar { $path }: { $error }.

column-remove = Remover coluna
column-move-left = Mover para a esquerda
column-move-right = Mover para a direita
column-add = Adicionar uma coluna
common-percent = { $value }%

## Network view

netmap-empty = Ainda não há rede para mostrar
netmap-empty-note = As entidades aparecem aqui depois de lidas e de informarem em que domínio de relógio estão.
netmap-focus-clock-path = o caminho do relógio de { $name }
netmap-focus-streams = os fluxos de { $name }
netmap-showing = Mostrando { $what }
netmap-devices = { $count ->
    [0] { $count } dispositivos
    [one] { $count } dispositivo
    [many] { $count } dispositivos
   *[other] { $count } dispositivos
}
netmap-bridges = { $count ->
    [0] { $count } switches
    [one] { $count } switch
    [many] { $count } switches
   *[other] { $count } switches
}
netmap-help-toggle = Como ler o mapa
stream-numbered = Fluxo { $index }
netmap-bridge = Switch
netmap-access-point = Ponto de acesso
netmap-plain-switch = Switch sem AVB
netmap-device = Dispositivo
netmap-this-computer = Este computador
netmap-connected = Conectado
netmap-advertised = Anunciado, nenhum listener pronto
netmap-advertised-unknown-domain = Anunciado, nenhum listener pronto (o domínio de relógio de { $listener } é desconhecido)
netmap-failed-at = A reserva falhou em { $bridge }: { $reason }
netmap-failed = A reserva falhou: { $reason }
netmap-no-bridge-on = Nenhum switch detectado em { $interface }
netmap-cannot-listen-on = Não é possível escutar o gPTP em { $interface }
netmap-behind-plain-switch = Atrás de um switch sem AVB
netmap-on-this-computer = Neste computador
netmap-path-not-reported = Caminho não informado
netmap-gptp-not-reported = gPTP não informado
netmap-domain = Domínio gPTP { $domain }
netmap-ptp-domain = Domínio PTP { $domain }
netmap-domain-unknown = Domínio desconhecido
netmap-synced = Sincronizado
netmap-sync = Sincronização
netmap-not-synced = Não sincronizado
netmap-triib-on = triib em { $interface }
netmap-through-count = { $count } em trânsito
netmap-out = { $count } de saída
netmap-in = { $count } de entrada
netmap-failed-count = { $count } com falha
netmap-advertised-only = Apenas anunciado
netmap-failed-state = Com falha
netmap-stream-item = { $talker } → { $listener } · { $state }
netmap-sending-unheard = Enviando, sem nenhum listener conhecido vinculado
netmap-no-listener = Nenhum listener conhecido
netmap-apart-no-path = O caminho não foi informado; segue o grandmaster { $grandmaster }
netmap-apart-unreported = Não informou o estado do gPTP
netmap-apart-no-neighbor = Nenhum switch detectado na interface deste computador
netmap-apart-cannot-listen = Este computador não consegue escutar o gPTP na sua interface
netmap-apart-plain-switch = Este computador está atrás de um switch que não participa do AVB, e nenhum dispositivo que o compartilha executa o AVB Lite ali, então ele não está em nenhum domínio
netmap-apart-on-this-computer = Roda neste computador; leia-a de outro computador para ver o estado do gPTP
netmap-switch-state = Não participa do AVB: representa os switches à frente dos dispositivos abaixo, que não encontraram switch AVB e recorreram ao AVB Lite, seguindo um mesmo grandmaster PTP
netmap-clock-tree = Árvore de relógio
netmap-no-grandmaster = Nenhum grandmaster detectado
netmap-grandmaster-is = Grandmaster: { $grandmaster }
netmap-needs-attention = Requer atenção
netmap-nodes-below = Nós abaixo
netmap-bridges-below = Switches abaixo
netmap-clock-path = Caminho do relógio
netmap-hops = Saltos até o grandmaster
netmap-link-delay = Atraso do link
netmap-bridge-port = Porta do switch
netmap-link-drops = Quedas do link
netmap-synced-to-grandmaster = Sincronizado com o grandmaster
netmap-host-no-gptp = Não sincronizado: este computador não executa gPTP
netmap-host-no-ptp = Não sincronizado: este computador não segue o grandmaster deste domínio
netmap-link-no-gptp = Não sincronizado: o gPTP não está ativo no link
netmap-ptp-offset-high = Não sincronizado: { $offset } em relação ao grandmaster, acima dos 50 µs que o AVB Lite permite
netmap-ptp-no-offset = Não sincronizado: não mediu nenhum offset em relação ao grandmaster
netmap-audio = Áudio
netmap-video = Vídeo
netmap-media-clock-streams = Fluxos de relógio de mídia
netmap-audio-streams = Fluxos de áudio
netmap-video-streams = Fluxos de vídeo
netmap-bound = { $count ->
    [0] { $count } vinculados
    [one] { $count } vinculado
    [many] { $count } vinculados
   *[other] { $count } vinculados
}
netmap-flowing = Fluindo
netmap-advertised-state = Anunciado
netmap-media-clock-stream = Fluxo de relógio de mídia
netmap-audio-stream = Fluxo de áudio
netmap-reaches = Chega até
netmap-passing-count = { $count ->
    [0] { $count } fluxos em trânsito
    [one] { $count } fluxo em trânsito
    [many] { $count } fluxos em trânsito
   *[other] { $count } fluxos em trânsito
}
netmap-through = Em trânsito
netmap-passing-through = Fluxos em trânsito
netmap-sending = Enviando
netmap-receiving = Recebendo
netmap-problems = Problemas
netmap-help-clock = O relógio flui do grandmaster, passando por cada switch, até todos os nós da árvore. Uma linha cinza tracejada é um link onde o gPTP não está ativo. Clique em um dispositivo ou no seu fio para inspecionar o caminho do relógio; clique no fundo para limpar a seleção.
netmap-help-domains = Cada área é um domínio de relógio. Em um domínio gPTP, o relógio desce do grandmaster pelos switches AVB. Em um domínio PTP, os dispositivos executam o AVB Lite e seguem seu grandmaster de ponta a ponta, sincronizados dentro de 50 µs; um cartão tracejado representa os switches sem AVB atrás dos quais alguns deles recorreram ao AVB Lite. Um dispositivo que não compartilha seu domínio com nenhum outro tem uma área própria.
netmap-help-media-clock = Apenas fluxos de relógio de mídia (CRF), desenhados como os de áudio: um fio para os quadros de cada fluxo em cada link, com a cor do talker. Clique em um fio para inspecionar seu fluxo ou em um dispositivo para ver seus fluxos; clique no fundo para limpar a seleção.
netmap-help-video = Apenas fluxos de vídeo, desenhados como os de áudio: um fio para os quadros de cada fluxo em cada link, com a cor do talker. Clique em um fio para inspecionar seu fluxo ou em um dispositivo para ver seus fluxos; clique no fundo para limpar a seleção.
netmap-help-audio = Cada fio representa os quadros de um fluxo em um link, e entra e sai de cada switch que atravessa. Um fluxo multicast tem um único fio enquanto os caminhos até seus listeners seguem juntos, e se ramifica onde eles se separam; um fluxo unicast, como os que o AVB Lite pode enviar, tem um fio próprio do talker até cada listener. A cor depende do talker: cada talker tem um matiz, e cada um de seus fluxos é um tom dele em todos os ramos. Pontos em movimento indicam que o áudio está fluindo, mesmo de um talker que envia sem nenhum listener conhecido; uma linha vermelha parada é uma reserva com falha e uma linha cinza parada é um fluxo anunciado sem nenhum listener pronto; ambas terminam onde a reserva termina. Os dispositivos na coluna do meio se conectam diretamente ao switch do grandmaster. Clique em um fio para inspecionar seu fluxo, em um fio compartilhado para ver todos os seus listeners, ou em um dispositivo para ver seus fluxos; clique no fundo para limpar a seleção.

## Connections

matrix-nothing-shown = Nenhum fluxo para mostrar
matrix-nothing-shown-note = Altere a pesquisa ou os filtros para ver mais fluxos.
matrix-empty = Nenhum fluxo para conectar
matrix-empty-note = Os fluxos de talker e de listener se encontram aqui depois que as entidades que os têm forem lidas.
matrix-all-streams = Todos os fluxos
matrix-filter = Filtrar fluxos
matrix-hide-unconnectable = Ocultar fluxos que não podem ser conectados
matrix-hide-lite = Ocultar entidades executando AVB Lite
matrix-hide-wireless = Ocultar entidades sem fio
matrix-hidden = { $count ->
    [0] { $count } fluxos ocultos
    [one] { $count } fluxo oculto
    [many] { $count } fluxos ocultos
   *[other] { $count } fluxos ocultos
}
matrix-own = As saídas de uma entidade não se conectam às suas próprias entradas.
matrix-working = Em andamento.
matrix-waiting-change = Aguardando a última alteração nesta entrada.
matrix-connected = Conectada e recebendo. Clique para desconectar.
matrix-bound-waiting = Vinculada, aguardando o fluxo do talker. Clique para desconectar.
matrix-bound-failed = Vinculada, mas a reserva do talker falhou: { $reason }. Clique para desconectar.
matrix-bound-formats-differ = Vinculada, mas os formatos diferem: o talker envia { $sent } e a entrada está configurada para { $set }. Clique para desconectar.
matrix-formats-match = Os formatos coincidem ({ $format }). Clique para conectar.
matrix-format-must-change = A entrada aceita { $sent }, mas está configurada para { $set }, então pode não tocar até que o formato mude. Clique para escolher um formato.
matrix-format-input = Mudar a entrada para
matrix-format-both = Mudar ambos para
matrix-format-talker-busy = O talker transmite para outros listeners, então o formato dele se mantém.
matrix-format-anyway = Conectar sem mudar os formatos
matrix-incompatible = A entrada não aceita { $sent }. Está configurada para { $set }.
format-samples-per-frame = { $format } ({ $count } amostras por quadro)
matrix-other-domain = Eles seguem domínios de relógio diferentes, então nenhum stream pode passar entre eles.
matrix-group-none = Sem conexão. Expanda para conectar os fluxos um a um.
matrix-group-connected = { $count ->
    [0] { $count } conectados. Expanda para ver cada um.
    [one] { $count } conectado. Expanda para vê-lo.
    [many] { $count } conectados. Expanda para ver cada um.
   *[other] { $count } conectados. Expanda para ver cada um.
}
matrix-outputs-expand = { $count ->
    [0] { $count } saídas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
    [one] { $count } saída de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
    [many] { $count } saídas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
   *[other] { $count } saídas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
}
matrix-outputs-collapse = { $count ->
    [0] { $count } saídas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
    [one] { $count } saída de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
    [many] { $count } saídas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
   *[other] { $count } saídas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
}
matrix-inputs-expand = { $count ->
    [0] { $count } entradas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
    [one] { $count } entrada de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
    [many] { $count } entradas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
   *[other] { $count } entradas de fluxo. Clique na seta para expandir ou no nome para inspecioná-la.
}
matrix-inputs-collapse = { $count ->
    [0] { $count } entradas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
    [one] { $count } entrada de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
    [many] { $count } entradas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
   *[other] { $count } entradas de fluxo. Clique na seta para recolher ou no nome para inspecioná-la.
}
matrix-stream-inspect = { $detail } Clique para inspecionar { $entity }.
matrix-point = Aponte para uma célula
matrix-point-note = para ver o talker e o listener e se os formatos são compatíveis.
matrix-legend-waiting = Vinculada, aguardando o fluxo
matrix-legend-trouble = Vinculada, algo está errado
matrix-legend-open = Conexão possível
matrix-legend-change = O formato da entrada precisa mudar antes
matrix-legend-incompatible = Formatos incompatíveis
matrix-legend-other-domain = Outro domínio de relógio
matrix-talker-outputs = Saídas de talker
matrix-listener-inputs = Entradas de listener

common-thousands-separator = {"."}
common-decimal-separator = {","}

## Diagnostics

diag-since-start = Contado desde que a entidade foi iniciada.
diag-stream-input = Entrada de fluxo
diag-stream-output = Saída de fluxo
diag-locked = { $count ->
    [0] não entrou em lock
    [one] entrou em lock uma vez
    [many] entrou em lock { $number } vezes
   *[other] entrou em lock { $number } vezes
}
diag-lost-lock = { $count ->
    [0] não perdeu o lock
    [one] perdeu o lock uma vez
    [many] perdeu o lock { $number } vezes
   *[other] perdeu o lock { $number } vezes
}
diag-frames-in = { $count ->
    [0] { $number } quadros recebidos
    [one] { $number } quadro recebido
    [many] { $number } quadros recebidos
   *[other] { $number } quadros recebidos
}
diag-frames-out = { $count ->
    [0] { $number } quadros enviados
    [one] { $number } quadro enviado
    [many] { $number } quadros enviados
   *[other] { $number } quadros enviados
}
diag-media-locked = { $count ->
    [0] não entrou em lock de mídia
    [one] entrou em lock de mídia uma vez
    [many] entrou em lock de mídia { $number } vezes
   *[other] entrou em lock de mídia { $number } vezes
}
diag-lost-media-lock = { $count ->
    [0] não perdeu o lock de mídia
    [one] perdeu o lock de mídia uma vez
    [many] perdeu o lock de mídia { $number } vezes
   *[other] perdeu o lock de mídia { $number } vezes
}
diag-interrupted = { $count ->
    [0] não foi interrompido
    [one] foi interrompido uma vez
    [many] foi interrompido { $number } vezes
   *[other] foi interrompido { $number } vezes
}
diag-out-of-sequence = { $count ->
    [0] { $number } quadros fora de sequência
    [one] { $number } quadro fora de sequência
    [many] { $number } quadros fora de sequência
   *[other] { $number } quadros fora de sequência
}
diag-media-resets = { $count ->
    [0] { $number } reinícios de mídia
    [one] { $number } reinício de mídia
    [many] { $number } reinícios de mídia
   *[other] { $number } reinícios de mídia
}
diag-timestamps-uncertain = { $count ->
    [0] sem timestamps incertos
    [one] timestamps incertos uma vez
    [many] timestamps incertos { $number } vezes
   *[other] timestamps incertos { $number } vezes
}
diag-no-timestamp = { $count ->
    [0] { $number } quadros sem timestamp
    [one] { $number } quadro sem timestamp
    [many] { $number } quadros sem timestamp
   *[other] { $number } quadros sem timestamp
}
diag-unsupported-format = { $count ->
    [0] { $number } quadros em formato não suportado
    [one] { $number } quadro em formato não suportado
    [many] { $number } quadros em formato não suportado
   *[other] { $number } quadros em formato não suportado
}
diag-late = { $count ->
    [0] { $number } quadros atrasados
    [one] { $number } quadro atrasado
    [many] { $number } quadros atrasados
   *[other] { $number } quadros atrasados
}
diag-early = { $count ->
    [0] { $number } quadros adiantados
    [one] { $number } quadro adiantado
    [many] { $number } quadros adiantados
   *[other] { $number } quadros adiantados
}
diag-started = { $count ->
    [0] não iniciou
    [one] iniciou uma vez
    [many] iniciou { $number } vezes
   *[other] iniciou { $number } vezes
}
diag-stopped = { $count ->
    [0] não parou
    [one] parou uma vez
    [many] parou { $number } vezes
   *[other] parou { $number } vezes
}
diag-reservation-failed = a reserva do talker falhou: { $reason }
diag-latency = { $microseconds } µs de latência acumulada

## AVB Lite

lite-active = Ativo
lite-active-untagged = Ativo, sem tag
lite-active-vlan = Ativo, VLAN { $vlan }
lite-capable = Compatível
lite-mode = Modo
lite-mode-capable = AVB (compatível com AVB Lite)
lite-because = Motivo
lite-fallback-none = não especificado
lite-fallback-endpoint = a declaração de outro endpoint chegou, então não há switch AVB entre eles
lite-fallback-unanswered = nove pedidos de peer delay ficaram sem resposta
lite-fallback-responders = dois ou mais responderam a um mesmo pedido de peer delay, então o switch não é AVB
lite-fallback-configured = configurado pelo operador ou por um controlador
lite-fallback-other = um motivo que o perfil não define
lite-other-profile = Outro perfil
lite-ptp-domain = { $profile }, domínio { $domain }
lite-offset = Offset
lite-offset-from = { $offset } em relação a { $grandmaster }
lite-media-vlan = VLAN de mídia
lite-untagged = Sem tag
lite-unicast = Unicast
lite-fanout = { $count ->
    [0] Até { $count } listeners por fluxo, depois multicast
    [one] Até { $count } listener por fluxo, depois multicast
    [many] Até { $count } listeners por fluxo, depois multicast
   *[other] Até { $count } listeners por fluxo, depois multicast
}
lite-link = Link
lite-bandwidth = Largura de banda
lite-egress-of = { $used } de { $link }, { $share }
lite-egress-of-assumed = { $used } de { $link }, { $share }, supondo um link de gigabit
lite-egress-reported = Conforme a entidade contabiliza seus fluxos admitidos.
lite-egress-worked-out = A partir dos formatos de suas saídas de fluxo conectadas.
lite-alarm-offset = Offset PTP de { $offset }, acima dos 50 µs que o AVB Lite permite
lite-alarm-egress = Tráfego de saída em { $share } do link, acima dos { $limit } que os fluxos podem ocupar

## AVB Wireless

wireless-station = Estação
wireless-access-point = Ponto de acesso
wireless-role = Função
wireless-mode = Modo
wireless-time = Tempo
wireless-mode-a-ftm = Mode A, 802.1AS sobre FTM
wireless-mode-a-tm = Mode A, 802.1AS sobre TM
wireless-mode-b = Mode B, a partir dos beacons
wireless-no-time = Sem sincronização
wireless-other-mode = Um modo que o perfil não define
wireless-locked = Em lock
wireless-holdover = Em holdover
wireless-not-locked = Sem lock
wireless-row-locked = Estação, em lock
wireless-row-holdover = Estação, em holdover
wireless-row-not-locked = Estação, sem lock
wireless-row-access-point = { $count ->
    [0] Ponto de acesso, { $count } estações
    [one] Ponto de acesso, { $count } estação
    [many] Ponto de acesso, { $count } estações
   *[other] Ponto de acesso, { $count } estações
}
wireless-link = Link
wireless-channel = canal { $channel }
wireless-not-known = Desconhecido
wireless-signal = Sinal
wireless-rate = Taxa
wireless-ftm-valid = { $share } válidas
wireless-rtt = ida e volta { $rtt }
wireless-bursts = { $count ->
    [0] rajadas de { $count } quadros
    [one] rajadas de { $count } quadro
    [many] rajadas de { $count } quadros
   *[other] rajadas de { $count } quadros
}
wireless-not-as-capable = FALSE, { $reason }
wireless-reason-bursts = o ponto de acesso concede rajadas FTM com tamanho diferente de três ou dois quadros
wireless-reason-measurement = nem FTM nem TM com o ponto de acesso
wireless-reason-signaling = nenhuma mensagem Signaling compatível com gPTP do ponto de acesso
wireless-reason-other = um motivo que o perfil não define
wireless-servo = Erro do servo
wireless-stations = Estações
wireless-station-count = { $count ->
    [0] { $count } estações
    [one] { $count } estação
    [many] { $count } estações
   *[other] { $count } estações
}
wireless-no-ftm = sem FTM
wireless-unserved = Listeners não atendidos
wireless-frame-budget = Orçamento de quadros
wireless-frame-use = { $used } de { $budget } quadros por segundo
wireless-stream-frames = Quadros de fluxo
wireless-frames-of = { $readdressed } para estações, { $unmapped } sem listener, { $dropped } descartados, { $restored } de estações
wireless-class-a-allowed = Permitida
wireless-class-a-not-allowed = Não permitida
wireless-alarm-not-locked = Tempo Wi-Fi sem lock com o ponto de acesso
wireless-alarm-holdover = Tempo Wi-Fi em holdover, perdeu o lock com o ponto de acesso
wireless-alarm-unserved = { $count ->
    [0] { $count } listeners na porta Wi-Fi não atendidos, acima do limite de unicast
    [one] { $count } listener na porta Wi-Fi não atendido, acima do limite de unicast
    [many] { $count } listeners na porta Wi-Fi não atendidos, acima do limite de unicast
   *[other] { $count } listeners na porta Wi-Fi não atendidos, acima do limite de unicast
}

## Firmware updates, in the inspector: an entity's firmware images, each a
## memory object it takes new firmware in, such as "Firmware" and
## "Coprocessor firmware" named by the device

firmware-section = Atualizações de firmware
firmware-image = Firmware
firmware-takes = Até { $size }
firmware-update = Atualizar a partir de um arquivo…
firmware-stop = Parar a atualização
firmware-dismiss = Limpar
firmware-choose-title = Escolha o arquivo para { $image }
firmware-read-failed = Não foi possível ler { $file }: { $error }
firmware-empty = { $file } está vazio.
firmware-too-large = { $file } tem { $size }, mais do que os { $most } que “{ $image }” aceita.
firmware-no-network = O triib não está na rede.
firmware-busy = Já há uma atualização da entidade em andamento.
firmware-size-mb = { $size } MB
firmware-size-kb = { $size } KB
firmware-starting = Iniciando com { $file }…
firmware-sending = Enviando { $file }: { $percent }%
firmware-stopping = Parando…
firmware-storing-percent = Gravando: { $percent }%
firmware-storing = Gravando…
firmware-restarting = Arquivo gravado. Reiniciando…
firmware-updated = Atualizado com { $file }
firmware-checking = Atualizado com { $file }. Verificando se a entidade mantém o firmware…
firmware-went-back = A entidade voltou ao firmware que tinha, { $version }: o novo firmware não continuou em execução.
firmware-came-back-other = A entidade voltou com { $version } em execução, não com o novo firmware.
firmware-stopped = Atualização interrompida. A entidade mantém o firmware que tinha.
firmware-failed-size = O arquivo é maior do que a entidade aceita.
firmware-failed-locked = A entidade está bloqueada por outro controlador.
firmware-failed-no-response = A entidade parou de responder.
firmware-failed-gone = A entidade ficou offline.
firmware-failed = Não foi possível atualizar: { $reason }.
firmware-failed-write = A entidade recusou o arquivo no byte { $offset }: { $reason }.
firmware-failed-rejected = A entidade verificou o arquivo e o recusou. Ela mantém o firmware que tinha.
firmware-failed-no-status = A entidade não informou se gravou o arquivo.
firmware-confirm-title = Atualizar o firmware?
firmware-confirm-body = { $entity } vai receber { $file } ({ $size }) como “{ $image }” e depois reiniciar com ele. A versão atual é { $version }. Os fluxos param até a entidade voltar, então mantenha-a ligada e conectada.
firmware-confirm-cancel = Cancelar
firmware-confirm-update = Atualizar
firmware-confirm-anyway = Atualizar mesmo assim
firmware-file = O arquivo é { $project } { $version } para { $chip }, ELF { $elf }.
firmware-confirm-coprocessor = Um coprocessador pode não manter nenhuma cópia do firmware que tinha: se este arquivo não funcionar, recuperar o dispositivo pode exigir um cabo. Envie somente um arquivo testado neste dispositivo.
firmware-doubt-coprocessor = Este arquivo é de um coprocessador, e “{ $image }” não é.
firmware-doubt-not-coprocessor = Este arquivo não parece ser de um coprocessador, e “{ $image }” é.
firmware-doubt-learned = Da última vez, “{ $image }” recebeu { $project } para { $chip }.
firmware-doubt-other = Este arquivo é parecido com o que “{ $image }” recebeu da última vez.
firmware-unsigned = O arquivo não está assinado: um dispositivo que verifica assinaturas o recusa.
firmware-runs-already = A entidade já executa este arquivo.

## Device log

device-log-section = Log do dispositivo
device-log-log = Log
device-log-show = Mostrar o log
device-log-title = Log de { $entity }
device-log-following = Acompanhando
device-log-paused = Pausado
device-log-away = Offline
device-log-copy = Copiar
device-log-save = Salvar…
device-log-empty = O log do dispositivo aparece aqui à medida que é lido.
device-log-boot = Inicialização { $boot }, { $seconds } s em execução
device-log-boot-reason = , reinício por { $reason }
device-log-boot-resets = { $count ->
    [0] , { $count } reinícios inesperados
    [one] , { $count } reinício inesperado
    [many] , { $count } reinícios inesperados
   *[other] , { $count } reinícios inesperados
}
device-log-restarted = O dispositivo reiniciou.
device-log-lost = { $count ->
    [0] { $count } bytes perdidos, escritos mais rápido do que eram lidos.
    [one] { $count } byte perdido, escrito mais rápido do que era lido.
    [many] { $count } bytes perdidos, escritos mais rápido do que eram lidos.
   *[other] { $count } bytes perdidos, escritos mais rápido do que eram lidos.
}
device-log-dropped = { $count ->
    [0] O dispositivo descartou { $count } linhas.
    [one] O dispositivo descartou { $count } linha.
    [many] O dispositivo descartou { $count } linhas.
   *[other] O dispositivo descartou { $count } linhas.
}
device-log-went-away = O dispositivo ficou offline.
device-log-came-back = O dispositivo voltou.
device-log-save-title = Salvar o log de { $entity }
device-log-saved = Salvo em { $path }
device-log-save-failed = Não foi possível salvar em { $path }: { $error }
device-log-crash = Dump de falha
device-log-crash-kept = { $size ->
    [0] { $size } bytes
    [one] { $size } byte
    [many] { $size } bytes
   *[other] { $size } bytes
}
device-log-crash-empty = Nenhum
device-log-crash-starting = Lendo…
device-log-crash-reading = Lendo: { $done } de { $total } bytes
device-log-crash-saved = { $size } bytes salvos em { $path }
device-log-crash-erasing = Apagando…
device-log-crash-erased = Apagado
device-log-crash-none = O dispositivo não guarda nenhum dump de falha.
device-log-crash-busy = Outro dump de falha já está sendo lido.
device-log-crash-save = Salvar em um arquivo…
device-log-crash-save-title = Salvar o dump de falha de { $entity }
device-log-crash-erase = Apagar
device-log-erase-title = Apagar o dump de falha?
device-log-erase-body = { $entity } vai deixar de guardar o dump de falha que tem. Salve-o primeiro para investigar a falha.
device-log-erase-cancel = Cancelar
device-log-erase-confirm = Apagar
device-log-network-stopped = A rede do triib parou.

## Log

log-all = Tudo
log-warnings = Avisos
log-pause = Pausar
log-resume = Retomar
log-clear = Limpar
log-empty = Todo quadro ATDECC que o triib envia e recebe aparece aqui, do mais recente para o mais antigo.
log-none-match = Nenhum quadro guardado corresponde ao filtro.
log-frames = { $count ->
    [0] { $count } quadros
    [one] { $count } quadro
    [many] { $count } quadros
   *[other] { $count } quadros
}
log-shown-of = { $shown } de { $all } quadros
log-sent = Enviado
log-heard = Recebido
log-not-decoded = Não decodificado
log-warning-short = O control_data_length indica { $missing } octetos além do fim do quadro.
log-warning-undecodable = Não pôde ser decodificado: { $error }.
log-warning-long-acmp = Está na forma longa do ACMP, que uma entidade Milan não pode enviar (Milan 1.3, 5.5.2.2).

## Channel mappings

mapping-section = Mapeamento de canais
mapping-inputs = Entradas
mapping-outputs = Saídas
mapping-port = porta { $number }
mapping-fixed = fixo
mapping-not-read = Ainda não lido.
mapping-no-clusters = Sem clusters.
mapping-no-streams = Sem fluxos de áudio.
mapping-none = Sem mapeamentos.
mapping-not-mapped = Não mapeado
mapping-cluster-numbered = Cluster { $index }

## Presets

presets-note = Um preset guarda as fontes de relógio, as taxas de amostragem, os formatos de fluxo, os controles e as conexões de cada entidade. Recuperá-lo altera o que estiver diferente.
presets-none = Nenhum preset salvo ainda.
presets-connections = { $count ->
    [0] { $count } conexões
    [one] { $count } conexão
    [many] { $count } conexões
   *[other] { $count } conexões
}
presets-recall = Recuperar
presets-delete = Excluir
presets-no-place = Não há onde guardar os presets: a pasta pessoal é desconhecida.
presets-undeletable = Não foi possível excluir { $path }: { $error }.
presets-saved = { $count ->
    [0] “{ $name }” salvo com { $count } entidades.
    [one] “{ $name }” salvo com { $count } entidade.
    [many] “{ $name }” salvo com { $count } entidades.
   *[other] “{ $name }” salvo com { $count } entidades.
}
presets-nothing-differs = Nada difere de “{ $name }”.
presets-recalling = { $count ->
    [0] Recuperando “{ $name }”: { $count } alterações.
    [one] Recuperando “{ $name }”: { $count } alteração.
    [many] Recuperando “{ $name }”: { $count } alterações.
   *[other] Recuperando “{ $name }”: { $count } alterações.
}
presets-missing = { $report } Ausentes ou não lidas: { $missing }.
presets-locked = Bloqueio por outro controlador: { $locked }. As alterações serão aplicadas ali quando o bloqueio for liberado.
presets-deleted = “{ $name }” excluído.
presets-host-note = Também guarda as entidades deste computador e as reinicia ao recuperar.
presets-host-endpoints = { $count } neste computador
presets-starting-host = Iniciando as entidades deste computador para “{ $name }”; o restante vem quando elas voltarem.

## Controls

control-numbered = Controle { $index }
control-not-shown = Não mostrado aqui
control-option = Opção { $number }

## Network errors

network-permission = O triib precisa de permissão para enviar e receber quadros Ethernet brutos.
network-needs-npcap = O triib precisa do Npcap para enviar e receber quadros Ethernet brutos.
network-npcap-administrators = O Npcap só permite que administradores enviem e recebam quadros Ethernet brutos. Execute o triib como administrador ou reinstale o Npcap sem a opção somente para administradores.

matrix-stream-format = { $format }.
matrix-stream-format-state = { $format }. { $state }.

## This computer's own entities

host-add-entity = Adicionar entidade
host-new-entity = Entidade do host { $number }
host-failed = Não foi possível adicionar a este computador: { $reason }
host-needs-clock = As entidades deste computador precisam de uma interface cabeada com relógio de hardware PTP
host-no-endpointd = As entidades deste computador precisam do avb-endpointd, que não está instalado
host-gptpd-silent = O gptpd não responde, então os fluxos deste computador não conseguem manter o horário gPTP
host-starting = Iniciando
host-starting-entity = Iniciando { $name }
host-setting-up = Preparando { $interface } para AVB
host-no-link = Sem link em { $interface }
host-starting-gptpd = Iniciando o gptpd
host-no-gptpd = O gptpd não está instalado, então os fluxos deste computador não conseguem manter o horário gPTP. Instale o gptpd, a partir das versões do triib ou do plaa.
host-gptpd-refused = Outro programa PTP, como um ptp4l executado manualmente, está rodando em { $interface }, então o gptpd não será iniciado
host-waiting-network = Aguardando a rede
host-elsewhere = O avb-endpointd roda em { $interface } para outro usuário ou como root, então as entidades deste computador rodam lá, não aqui
host-foreign-mrp = Outro programa faz declarações MSRP ou MVRP em { $interface } a partir do endereço deste computador e pode retirar aquilo de que os fluxos deste computador precisam
host-alarm-foreign-mrp = Outro programa neste computador faz declarações MSRP ou MVRP em { $interface }
host-state = Estado
host-streaming = Transmitindo
host-waiting = Aguardando um listener
host-listening = Escutando
host-bound = Vinculado, aguardando o talker
host-unbound = Não vinculado
host-audio-from = Áudio de
host-audio-to = Áudio para
host-channels = Canais
host-virtual-device = Dispositivo virtual
host-add-stream = Adicionar fluxo
host-add-audio-input = Entrada de áudio
host-add-audio-output = Saída de áudio
host-add-clock-input = Entrada de relógio de mídia
host-add-clock-output = Saída de relógio de mídia
host-remove-stream = Remover fluxo
host-silence = Silêncio
host-tone = Tom de teste
host-nowhere = Lugar nenhum
host-default-device = Dispositivo padrão
host-remove = Remover deste computador

mac-audio-device = Dispositivo de áudio
mac-no-audio-device = Nenhum enquanto nenhum fluxo estiver conectado
mac-entity-note = O macOS executa esta entidade. Enquanto algum de seus fluxos estiver conectado, o macOS cria o dispositivo de áudio pelo qual os apps reproduzem e gravam, com tantos canais em cada sentido quanto a configuração definir.
mac-open-audio-midi-setup = Abrir Configuração de Áudio e MIDI
mac-avb-off = O AVB está desligado em { $interface }, então este Mac não tem uma entidade AVB própria. Ative-o no navegador de dispositivos de rede da Configuração de Áudio e MIDI.
mac-avb-held = Enquanto o triib está aberto, o AVB próprio deste Mac em { $interface } não responde a outros controladores.
mac-alarm-own-clock = Perde áudio recebido enquanto segue { $clock }
mac-follow-clock = Seguir { $source }

listen-section = Ouvir
listen-start = Ouvir
listen-stop = Parar de ouvir
listen-source = Ouve
listen-received = O que recebe
listen-sent = O que envia no fluxo { $number } ({ $channels } canais)
listen-sent-needs-macos = Ouvir o que este Mac envia requer o macOS 14.2 ou posterior.
listen-channels = Canais
listen-channel = Canal { $number }
listen-channel-pair = Canais { $first }–{ $last }
listen-output = Saída
listen-default-output = Saída padrão
listen-gain = Ganho
listen-gain-db = { $db } dB
listen-starting = Iniciando…
listen-waiting-input = Aguardando { $device }, que o macOS cria enquanto algum dos fluxos da entidade estiver conectado.
listen-waiting-output = Aguardando { $device }.
listen-playing = Reproduzindo, com picos de { $db } dB
listen-playing-silent = Reproduzindo, em silêncio
