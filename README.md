# Motirô — Preview local

Este repositório contém uma página estática (UI de operação do bar "MOTIRÔ") pronta para visualização no navegador.

**O que foi criado**
- `index.html`: cópia da UI para visualização em `/workspaces/motiro/index.html`.
- `preview.sh`: script para iniciar um servidor HTTP simples e visualizar localmente na porta `8000`.

**Como visualizar localmente (passo a passo)**

1. Entre na pasta do projeto:

    `cd /workspaces/motiro`

2. Torne o script executável (uma vez):

    `chmod +x preview.sh`

3. Inicie o servidor (duas opções):

    - Usando o script criado:

      `./preview.sh`

    - Ou diretamente com Python 3:

      `python3 -m http.server 8000`

4. Abra no navegador:

    `"$BROWSER" http://localhost:8000/index.html`

    - Para ver a versão apenas-leitura (sem controles admin):
      `"$BROWSER" http://localhost:8000/index.html?mode=viewer`

**Arquivos importantes no repositório**
- `index.html` — página estática gerada.
- `preview.sh` — script para preview local.
- `README.md` — (este arquivo) instruções para execução.

**Notas técnicas e limitações**
- A UI usa CDN para Tailwind e Font Awesome; portanto o preview precisa de conexão com a internet.
- Estado (checklists, rotação) é salvo no `localStorage` do navegador — nada é persistido no servidor.

**Próximos passos que posso fazer para você**
- Iniciar o servidor aqui no contêiner e deixá-lo em background.
- Adicionar um `Makefile` ou container Docker para preview mais robusto.
- Publicar em um serviço estático (GitHub Pages, Netlify) e gerar o link público.

Se quiser que eu execute algum dos próximos passos, me diga qual.

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="utf-8" />
    <!-- Viewport otimizado para iOS/Android/desktop; permite zoom (acessibilidade) e safe-area -->
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover" />
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="format-detection" content="telephone=no">
    <title>MOTIRÔ | Ops Bar Central</title>

    <!-- Tailwind (dev CDN) -->
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;800&family=Amatic+SC:wght@400;700&display=swap" rel="stylesheet" />
    <script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/js/all.min.js" defer></script>

    <style>
        :root{
            --wood-dark:#0f0805;
            --neon-amber:#ffaa00;
            --neon-glow:rgba(255,170,0,0.5);
            --glass-bg:rgba(20,12,8,0.94);
            --border-light:rgba(255,200,150,0.15);
        }

        html, body {
            height: 100%;
            margin: 0;
            font-family: 'Outfit', system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial;
            -webkit-font-smoothing:antialiased;
            -moz-osx-font-smoothing:grayscale;
            -webkit-text-size-adjust:100%;
            background-color: var(--wood-dark);
            color: #e5e5e5;
            background-image: radial-gradient(circle at 50% 0%, #3a2214 0%, var(--wood-dark) 90%);
            /* avoid iOS "rubber band" scroll jump on inputs */
            overscroll-behavior-y: contain;
        }

        /* Safe area for notch devices */
        body { padding-bottom: env(safe-area-inset-bottom); padding-left: env(safe-area-inset-left); padding-right: env(safe-area-inset-right); }

        .hand-font { font-family: 'Amatic SC', cursive; letter-spacing: .05em; font-weight:700; }

        .glass-panel {
            background: var(--glass-bg);
            backdrop-filter: blur(12px);
            border: 1px solid var(--border-light);
            box-shadow: 0 4px 30px rgba(0,0,0,0.6);
        }

        /* Custom checkbox */
        .custom-checkbox input:checked + div {
            background-color: var(--neon-amber);
            border-color: var(--neon-amber);
        }
        .custom-checkbox input:checked + div i { color: black; display:block; }

        /* Scrollbar thin */
        ::-webkit-scrollbar { height: 6px; width: 6px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background: rgba(92,58,34,0.6); border-radius: 6px; }

        /* visibility utilities */
        body.mode-viewer .admin-only { display: none !important; }
        body.mode-admin .viewer-only { display: none !important; }

        .neon-text { text-shadow: 0 0 10px var(--neon-glow); }

        /* contenteditable hover */
        [contenteditable="true"]:hover {
            background: rgba(255,255,255,0.04);
            outline: 1px dashed rgba(255,170,0,0.22);
            border-radius: 6px;
        }

        /* Responsive optimizations */
        nav .max-w-7xl { max-width: 1200px; }
        main.max-w-7xl { max-width: 1100px; }

        /* Ensure inputs/buttons are touch-friendly */
        button, input, select, textarea { -webkit-tap-highlight-color: rgba(255,255,255,0.05); touch-action: manipulation; }
        button { min-height: 38px; min-width: 44px; }

        /* Make images responsive if present later */
        img { max-width: 100%; height: auto; display:block; }

        /* Fix for iOS position:fixed issues with keyboard — use top/bottom offsets via safe-area insets where needed */

        /* Small screens adjustments for readability */
        @media (max-width: 640px) {
            .hand-font { font-size: 1.5rem; }
            .text-3xl { font-size: 1.6rem; }
            nav .px-4 { padding-left: 12px; padding-right: 12px; }
            .glass-panel { border-radius: 12px; }
            .admin-only .px-3 { padding-left: 10px; padding-right: 10px; }
        }
    </style>
</head>
<body class="mode-admin pb-32 selection:bg-orange-500 selection:text-white">

    <!-- NAV / HEADER -->
    <nav class="sticky top-0 z-40 glass-panel border-b-0 border-b border-orange-500/10">
        <div class="max-w-7xl mx-auto px-4 py-3 flex justify-between items-center">
            <div class="flex items-center gap-3">
                <div class="w-10 h-10 rounded-full border-2 border-orange-500 flex items-center justify-center shadow-[0_0_15px_rgba(255,170,0,0.3)] bg-black/50">
                    <i class="fa-solid fa-martini-glass-citrus text-orange-500 text-sm" aria-hidden="true"></i>
                </div>
                <div>
                    <h1 class="text-3xl hand-font leading-none text-orange-100">MOTIRÔ</h1>
                    <p class="text-[9px] uppercase tracking-[0.2em] text-orange-500/80 font-bold">Bar Central Ops</p>
                </div>
            </div>

            <div class="flex items-center gap-3">
                <div id="access-badge" class="px-3 py-1 rounded bg-orange-900/30 border border-orange-500/30 text-[10px] font-bold uppercase text-orange-400">
                    Admin
                </div>
                <button id="btn-config" onclick="openConfigModal()" class="admin-only w-9 h-9 rounded-full bg-white/5 text-gray-400 hover:text-white hover:bg-white/10 transition flex items-center justify-center border border-white/5" title="Configurações">
                    <i class="fa-solid fa-gear" aria-hidden="true"></i>
                </button>
                <button id="btn-share" onclick="openShareModal()" class="admin-only w-9 h-9 rounded-full bg-gradient-to-br from-orange-600 to-amber-700 text-white shadow-lg hover:scale-105 transition flex items-center justify-center" title="Compartilhar">
                    <i class="fa-solid fa-share-nodes" aria-hidden="true"></i>
                </button>
            </div>
        </div>
    </nav>

    <main class="max-w-7xl mx-auto p-4 space-y-6 mt-2">

        <!-- HEADER DA OPERAÇÃO -->
        <section class="glass-panel rounded-xl p-5 border-l-4 border-orange-500 relative overflow-hidden">
            <div class="flex flex-col md:flex-row justify-between items-start md:items-end gap-4 relative z-10">
                <div class="max-w-2xl w-full">
                    <div class="flex justify-between items-center w-full mb-1">
                         <h2 class="hand-font text-2xl text-orange-200 flex items-center gap-2">
                            <i class="fa-solid fa-bolt text-orange-500" aria-hidden="true"></i> The Briefing
                        </h2>
                        <select id="day-select" onchange="renderAll()" class="bg-black/40 text-xl hand-font text-orange-500 outline-none cursor-pointer border border-orange-500/30 rounded px-2 py-1 font-bold appearance-none text-center">
                            <option value="QUARTA">Quarta-Feira</option>
                            <option value="QUINTA">Quinta-Feira</option>
                            <option value="SEXTA" selected>Sexta-Feira</option>
                            <option value="SABADO">Sábado</option>
                            <option value="DOMINGO">Domingo (Limpeza)</option>
                        </select>
                    </div>
                    <p id="daily-quote" class="text-sm text-gray-300 italic font-light border-l-2 border-orange-500/30 pl-3">"Carregando frase..."</p>
                </div>
            </div>
        </section>

        <!-- TABS -->
        <div class="grid grid-cols-3 gap-2 p-1 bg-black/40 rounded-xl border border-white/5">
            <button onclick="switchTab('escala')" id="tab-escala" class="py-2 rounded-lg text-xs font-bold uppercase transition bg-orange-600 text-white shadow-lg">Escala & Pia</button>
            <button onclick="switchTab('checklist')" id="tab-checklist" class="py-2 rounded-lg text-xs font-bold uppercase transition text-gray-400 hover:text-white">Tarefas & Check</button>
            <button onclick="switchTab('relatorio')" id="tab-relatorio" class="py-2 rounded-lg text-xs font-bold uppercase transition text-gray-400 hover:text-white">Relatório RH</button>
        </div>

        <!-- VIEW: ESCALA -->
        <div id="view-escala" class="space-y-6 animate-fade-in">

            <!-- CONTROLES ADMIN -->
            <div class="admin-only flex justify-between items-center bg-orange-900/10 p-3 rounded-lg border border-orange-500/10">
                <span class="text-[10px] text-orange-400 uppercase font-bold tracking-widest"><i class="fa-solid fa-users" aria-hidden="true"></i> Gestão do Time</span>
                <div class="flex gap-2">
                    <button onclick="smartRotateStaff()" class="px-3 py-1.5 bg-black/40 hover:bg-orange-500/20 rounded border border-white/10 text-[10px] font-bold uppercase text-white transition">
                        <i class="fa-solid fa-rotate" aria-hidden="true"></i> Rodar Posições
                    </button>
                    <button onclick="openStaffModal()" class="px-3 py-1.5 bg-black/40 hover:bg-orange-500/20 rounded border border-white/10 text-[10px] font-bold uppercase text-white transition">
                        <i class="fa-solid fa-pen" aria-hidden="true"></i> Editar
                    </button>
                </div>
            </div>

            <!-- GRID PRINCIPAL -->
            <div id="staff-grid" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
                <!-- render via JS -->
            </div>

            <!-- PAUSAS -->
            <section class="glass-panel rounded-xl overflow-hidden border border-orange-500/20">
                <div class="p-3 bg-black/40 border-b border-orange-500/10 flex justify-between items-center">
                    <div>
                        <h3 class="hand-font text-xl text-white flex items-center gap-2"><i class="fa-regular fa-clock text-orange-400" aria-hidden="true"></i> Pausas (15min)</h3>
                        <p class="text-[10px] text-gray-400">Início obrigatório: 02:00 AM</p>
                    </div>
                    <div class="text-[10px] px-2 py-1 rounded bg-green-900/30 text-green-400 border border-green-500/20">Monitoramento Ativo</div>
                </div>
                <div class="overflow-x-auto max-h-64 overflow-y-auto">
                    <table class="w-full text-left text-sm">
                        <thead class="bg-white/5 text-orange-500/70 text-[10px] uppercase font-bold sticky top-0 backdrop-blur-md">
                            <tr>
                                <th class="p-3">Saída - Volta</th>
                                <th class="p-3">Quem</th>
                                <th class="p-3">Cobertura</th>
                                <th class="p-3 text-center admin-only">Check</th>
                            </tr>
                        </thead>
                        <tbody id="breaks-list" class="divide-y divide-white/5"></tbody>
                    </table>
                </div>
            </section>
        </div>

        <!-- VIEW: CHECKLIST -->
        <div id="view-checklist" class="hidden space-y-6 animate-fade-in">
            <div id="checklist-header" class="flex flex-col md:flex-row items-start md:items-center justify-between p-4 bg-orange-500/10 rounded-lg border border-orange-500/20 gap-3">
                <div>
                    <h3 class="font-bold text-orange-200 text-sm"><i class="fa-solid fa-clipboard-list" aria-hidden="true"></i> Força Tarefa de Fechamento</h3>
                    <p class="text-[10px] text-gray-400">Foco em Estoque (Pesado) vs Finalização (Leve).</p>
                </div>
                <div class="flex gap-2 w-full md:w-auto">
                    <button onclick="shareTaskScale()" class="flex-1 md:flex-none text-[10px] bg-green-900/30 text-green-300 px-3 py-2 rounded border border-green-500/20 hover:bg-green-900/50 flex items-center justify-center gap-2">
                        <i class="fa-brands fa-whatsapp" aria-hidden="true"></i> Compartilhar Squads
                    </button>
                    <button onclick="resetChecks()" class="admin-only text-[10px] bg-red-900/30 text-red-300 px-3 py-2 rounded border border-red-500/20 hover:bg-red-900/50">
                        Resetar
                    </button>
                </div>
            </div>

            <div id="checklist-container" class="grid grid-cols-1 gap-6"></div>

            <div id="sunday-checkout-btn" class="hidden">
                <button onclick="sundayCheckout()" class="w-full py-4 rounded-xl bg-gradient-to-r from-orange-700 to-amber-700 text-white font-bold text-lg shadow-lg hover:scale-[1.02] transition">
                    <i class="fa-solid fa-check-double" aria-hidden="true"></i> REALIZAR CHECKOUT DOMINGO
                </button>
            </div>
        </div>

        <!-- VIEW: RELATÓRIO -->
        <div id="view-relatorio" class="hidden space-y-6 animate-fade-in">
            <div class="glass-panel p-6 rounded-xl text-center">
                <div class="w-16 h-16 bg-gradient-to-br from-orange-500 to-amber-700 rounded-full flex items-center justify-center mx-auto mb-4 shadow-lg shadow-orange-500/20">
                    <i class="fa-solid fa-file-signature text-2xl text-white" aria-hidden="true"></i>
                </div>
                <h3 class="text-2xl font-bold text-white mb-2">Relatório Gerencial</h3>
                <p class="text-xs text-gray-400 mb-6 max-w-md mx-auto">Resumo automático da operação para envio aos Sócios e RH.</p>

                <div id="report-preview" class="bg-black/50 p-4 rounded-lg border border-white/10 text-left font-mono text-xs text-gray-300 mb-4 h-64 overflow-y-auto custom-scroll" contenteditable="true">
                    <!-- Preview do texto -->
                </div>

                <div class="flex gap-3 justify-center">
                    <button onclick="generateReport()" class="px-6 py-3 bg-white/5 hover:bg-white/10 rounded-lg text-sm font-bold text-white border border-white/10 flex items-center gap-2">
                        <i class="fa-solid fa-arrows-rotate" aria-hidden="true"></i> Atualizar
                    </button>
                    <button onclick="copyReport()" class="px-6 py-3 bg-green-600 hover:bg-green-500 rounded-lg text-sm font-bold text-white shadow-lg flex items-center gap-2">
                        <i class="fa-brands fa-whatsapp" aria-hidden="true"></i> Enviar
                    </button>
                </div>
            </div>

            <div class="glass-panel p-5 rounded-xl border-t-2 border-blue-500/30">
                <h4 class="font-bold text-blue-200 mb-3 text-sm">Feedback da Operação (Staff)</h4>
                <div id="rating-stars" class="flex gap-1 mb-3"></div>
                <textarea id="feedback-text" class="w-full bg-black/30 border border-white/10 rounded p-3 text-xs text-white h-20 focus:border-blue-500 outline-none" placeholder="Reportar quebras, faltas ou ocorrências..."></textarea>
                <button onclick="sendFeedback()" class="mt-2 w-full bg-blue-900/50 hover:bg-blue-800 text-blue-200 py-2 rounded text-xs font-bold uppercase border border-blue-500/30">Enviar Feedback ao Gestor</button>
            </div>
        </div>

    </main>

    <!-- MODALS (compactados, same as original) -->
    <div id="modal-share" class="fixed inset-0 bg-black/90 hidden z-50 flex items-center justify-center p-4 backdrop-blur-sm">
        <div class="glass-panel w-full max-w-md rounded-xl p-6 border border-orange-500/20 relative">
            <button onclick="closeModal('modal-share')" class="absolute top-4 right-4 text-gray-500 hover:text-white"><i class="fa-solid fa-times"></i></button>
            <h3 class="hand-font text-3xl text-white mb-6 text-center">Links de Acesso</h3>
            <div class="space-y-4">
                <div class="bg-white/5 p-4 rounded-lg border border-orange-500/20">
                    <p class="text-[10px] text-orange-400 font-bold uppercase mb-2"><i class="fa-solid fa-crown"></i> Link Líderes (Admin)</p>
                    <div class="flex gap-2">
                        <input id="link-admin" readonly class="flex-1 bg-black/50 border border-white/10 rounded px-3 py-2 text-xs text-gray-400 font-mono" />
                        <button onclick="copyLink('link-admin')" class="bg-orange-600 text-white px-3 rounded hover:bg-orange-500"><i class="fa-regular fa-copy"></i></button>
                    </div>
                </div>
                <div class="bg-white/5 p-4 rounded-lg border border-green-500/20">
                    <p class="text-[10px] text-green-400 font-bold uppercase mb-2"><i class="fa-solid fa-users"></i> Link Equipe (Feedback)</p>
                    <div class="flex gap-2">
                        <input id="link-staff" readonly class="flex-1 bg-black/50 border border-white/10 rounded px-3 py-2 text-xs text-gray-400 font-mono" />
                        <button onclick="copyLink('link-staff')" class="bg-green-600 text-white px-3 rounded hover:bg-green-500"><i class="fa-regular fa-copy"></i></button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div id="modal-staff" class="fixed inset-0 bg-black/90 hidden z-50 flex items-center justify-center p-4 backdrop-blur-sm">
        <div class="glass-panel w-full max-w-md rounded-xl p-6 border border-orange-500/20 relative">
            <h3 class="hand-font text-2xl text-white mb-4">Gerenciar Equipe</h3>
            <div id="staff-editor-list" class="max-h-60 overflow-y-auto space-y-2 mb-4 pr-2 custom-scroll"></div>
            <div class="flex gap-2">
                <input id="new-staff-name" placeholder="Nome..." class="flex-1 bg-black/40 border border-white/10 rounded px-3 text-sm text-white focus:border-orange-500 outline-none" />
                <button onclick="addStaff()" class="bg-orange-600 text-white px-4 rounded font-bold hover:bg-orange-500">+</button>
            </div>
            <div class="mt-4 flex justify-end gap-2">
                <button onclick="closeModal('modal-staff')" class="text-xs text-gray-400 hover:text-white px-3">Fechar</button>
                <button onclick="saveStaffConfig()" class="bg-green-700 text-white px-4 py-2 rounded text-xs font-bold uppercase hover:bg-green-600">Salvar</button>
            </div>
        </div>
    </div>

    <div id="modal-config" class="fixed inset-0 bg-black/90 hidden z-50 flex items-center justify-center p-4 backdrop-blur-sm">
        <div class="glass-panel w-full max-w-sm rounded-xl p-6 border border-orange-500/20 relative">
            <h3 class="hand-font text-2xl text-white mb-4">Configurações</h3>
            <label class="block text-xs text-gray-400 mb-2 uppercase font-bold">WhatsApp Gestor/Sócios</label>
            <input id="config-phone" placeholder="Ex: 5511999999999" class="w-full bg-black/40 border border-white/10 rounded px-3 py-2 text-white mb-4 focus:border-orange-500 outline-none" />
            <label class="block text-xs text-gray-400 mb-2 uppercase font-bold">Aviso</label>
            <p class="text-[10px] text-gray-500 mb-4">Edições no texto do checklist são salvas automaticamente no navegador deste dispositivo.</p>
            <div class="flex justify-end gap-2">
                <button onclick="closeModal('modal-config')" class="text-xs text-gray-400 hover:text-white px-3">Cancelar</button>
                <button onclick="saveConfig()" class="bg-orange-600 text-white px-4 py-2 rounded text-xs font-bold uppercase hover:bg-orange-500">Salvar</button>
            </div>
        </div>
    </div>

    <script>
        // --- DATA / STRUCTURE ---
        const ROLES_DEF = [
            { id: 'b1', title: 'Bartender | Drinks 1', type: 'bartender', icon: '🍸' },
            { id: 'b2', title: 'Bartender | Drinks 2', type: 'bartender', icon: '🍸' },
            { id: 'b3', title: 'Bartender | Drinks 3', type: 'bartender', icon: '🍸' },
            { id: 'bb1', title: 'Barback | Suporte', type: 'barback', icon: '📦' },
            { id: 'bb2', title: 'Barback | Suporte', type: 'barback', icon: '🧼' },
            { id: 'bb3', title: 'Barback | Suporte', type: 'barback', icon: '🏃' },
            { id: 'c1', title: 'Runner | Combos', type: 'runner', icon: '🧊' },
            { id: 'c2', title: 'Runner | Cerveja', type: 'runner', icon: '🍺' }
        ];

        const SQUADS = {
            'stock_team': {
                name: 'Squad Estoque & Pesado',
                description: 'Foco em logística e limpeza pesada',
                specificIndices: [0,1,3,4,7],
                color: 'bg-blue-900/40 text-blue-200 border-blue-500/30'
            },
            'bar_final_team': {
                name: 'Squad Finalização Bar',
                description: 'Limpeza fina e finalização',
                specificIndices: [2,5,6],
                color: 'bg-amber-900/40 text-amber-200 border-amber-500/30'
            }
        };

        const DEFAULT_CHECKLIST = {
            abertura: ["Verificar Gás", "Cortar frutas", "Abastecer gelo", "Limpar chão", "Puxar estoque"],
            operacao: ["Reposição tinas", "Esvaziar lixos", "Organizar pias", "Recolher copos", "Transporte"],
            fechamento_pesado: ["Puxar estoque", "Verificar PVPS", "Organizar caixotes", "Lavar chão", "Retirar lixos"],
            fechamento_leve: ["Desmontar praças", "Guardar utensílios", "Embalar insumos", "Limpeza fina", "Lavar tinas"],
            domingo: ["Limpeza prateleiras", "Limpeza utensílios", "Limpeza coolers", "Verificar PVPS", "Descarte insumos"]
        };

        const QUOTES = [
            "Sozinho vou mais rápido, juntos vamos mais longe.",
            "Gentileza gera gentileza no balcão.",
            "Transforme pressão em paixão.",
            "O detalhe faz a experiência do cliente."
        ];

        let state = {
            staff: ["Higor", "Pedro", "Joel", "Ellen", "Matheus", "Emerson", "Luiz H.", "Bruno"],
            rotationOffset: 0,
            checks: {},
            breaksDone: {},
            checklistData: JSON.parse(JSON.stringify(DEFAULT_CHECKLIST)),
            managerPhone: "",
            currentRating: 0,
            assignments: {}
        };

        // --- INIT ---
        function init() {
            // load saved
            try {
                const saved = localStorage.getItem('motiro_v10_state');
                if (saved) {
                    const parsed = JSON.parse(saved);
                    state = { ...state, ...parsed };
                    if (!state.checklistData) state.checklistData = JSON.parse(JSON.stringify(DEFAULT_CHECKLIST));
                    if (!state.assignments) state.assignments = {};
                }
            } catch (e) {
                console.warn('Erro ao carregar estado:', e);
            }

            // mode via URL
            const params = new URLSearchParams(window.location.search);
            const mode = params.get('mode') || 'admin';
            document.body.className = 'mode-' + mode;

            if (mode === 'viewer') {
                const badge = document.getElementById('access-badge');
                if (badge) {
                    badge.textContent = 'Equipe';
                    badge.className = "px-3 py-1 rounded bg-green-900/30 border border-green-500/30 text-[10px] font-bold uppercase text-green-400";
                }
            }

            renderQuote();
            renderRatingButtons();
            renderAll();
        }

        function renderAll() {
            const day = document.getElementById('day-select').value;
            renderSchedule(day);
            renderBreaks(day);
            renderChecklist(day);
            if (!document.getElementById('view-relatorio').classList.contains('hidden')) generateReport();
        }

        function renderQuote() {
            const el = document.getElementById('daily-quote');
            if (el) el.textContent = QUOTES[new Date().getDate() % QUOTES.length];
        }

        // --- ESCALA / PIA ---
        function renderSchedule(day) {
            const container = document.getElementById('staff-grid');
            container.innerHTML = '';

            const assignments = new Array(ROLES_DEF.length).fill(null);

            state.staff.forEach((person, idx) => {
                if (idx >= ROLES_DEF.length) return;
                const roleIdx = (idx + state.rotationOffset) % ROLES_DEF.length;
                const role = ROLES_DEF[roleIdx];
                assignments[roleIdx] = person;

                let colorClass = "border-gray-500/30 text-gray-400";
                let bgBadge = "bg-gray-800";
                if (role.type === 'bartender') { colorClass = "border-amber-500/40 text-amber-400"; bgBadge = "bg-amber-900/40 text-amber-100"; }
                if (role.type === 'barback') { colorClass = "border-orange-600/40 text-orange-400"; bgBadge = "bg-orange-900/40 text-orange-100"; }
                if (role.type === 'runner') { colorClass = "border-blue-400/30 text-blue-300"; bgBadge = "bg-blue-900/40 text-blue-100"; }

                // Pia times
                let extraNote = "";
                if (role.type === 'barback') {
                    const bbIndices = ROLES_DEF.map((r,i) => r.type === 'barback' ? i : -1).filter(i => i !== -1);
                    const myBBPosition = bbIndices.indexOf(roleIdx);
                    let times = [];
                    if (day === 'SEXTA' || day === 'SABADO') times = ["23:30 - 01:40","01:40 - 03:50","03:50 - 06:00 (Fecha)"];
                    else times = ["23:30 - 01:00","01:00 - 02:30","02:30 - 04:00 (Fecha)"];
                    if (myBBPosition > -1 && times[myBBPosition]) {
                        extraNote = `<div class="mt-3 pt-2 border-t border-white/5 flex justify-between items-center">
                                        <span class="text-[10px] font-bold uppercase text-blue-300 flex items-center gap-1"><i class="fa-solid fa-sink"></i> Pia</span>
                                        <span class="text-[10px] bg-blue-900/50 px-2 py-0.5 rounded text-blue-200 font-mono">${times[myBBPosition]}</span>
                                     </div>`;
                    }
                }

                container.insertAdjacentHTML('beforeend', `
                    <div class="glass-panel p-4 rounded-lg border-l-2 ${colorClass} relative group transition hover:bg-white/5">
                        <div class="flex justify-between items-start mb-2">
                            <span class="text-[10px] font-bold uppercase px-2 py-1 rounded ${bgBadge}" contenteditable="true" onblur="updateRoleTitle(${roleIdx}, this.innerText)">${role.title}</span>
                            <span class="text-xl opacity-80">${role.icon}</span>
                        </div>
                        <h4 class="text-2xl font-bold text-white mb-1 truncate">${person}</h4>
                        ${extraNote}
                        <button onclick="shareIndividual('${escapeJs(person)}', '${escapeJs(role.title)}', '${day}')" class="absolute top-2 right-2 opacity-0 group-hover:opacity-100 transition text-green-500 hover:scale-110 bg-black/50 rounded-full w-6 h-6 flex items-center justify-center">
                            <i class="fa-brands fa-whatsapp"></i>
                        </button>
                    </div>
                `);
            });

            state.assignments[day] = assignments;
            save();
        }

        function escapeJs(s) {
            return String(s).replace(/'/g,"\\'");
        }

        // --- PAUSAS ---
        function renderBreaks(day) {
            const tbody = document.getElementById('breaks-list');
            tbody.innerHTML = '';
            if (day === 'DOMINGO') {
                tbody.innerHTML = `<tr><td colspan="4" class="p-4 text-center text-gray-500 text-xs">Sem escala de pausas no Domingo.</td></tr>`;
                return;
            }

            let time = new Date();
            time.setHours(2,0,0);

            const dayOffsets = { 'QUARTA':0, 'QUINTA':2, 'SEXTA':4, 'SABADO':6 };
            const offset = dayOffsets[day] || 0;

            let breakStaff = [...state.staff];
            for (let k=0;k<offset;k++) breakStaff.push(breakStaff.shift());

            breakStaff.forEach((person,i) => {
                const cover = breakStaff[(i+1) % breakStaff.length];
                const startStr = time.toLocaleTimeString('pt-BR', {hour:'2-digit', minute:'2-digit'});
                time.setMinutes(time.getMinutes()+15);
                const endStr = time.toLocaleTimeString('pt-BR', {hour:'2-digit', minute:'2-digit'});

                const id = `${day}-${startStr}-${person}`;
                const isChecked = !!state.breaksDone[id];

                tbody.insertAdjacentHTML('beforeend', `
                    <tr class="hover:bg-white/5 transition border-b border-white/5">
                        <td class="p-3 font-mono text-xs text-orange-400 whitespace-nowrap">${startStr} - ${endStr}</td>
                        <td class="p-3 font-bold text-sm ${isChecked ? 'text-green-500 line-through opacity-50' : 'text-white'}">${person}</td>
                        <td class="p-3 text-xs text-gray-400">Cobre: <span class="text-orange-200">${cover}</span></td>
                        <td class="p-3 text-center admin-only">
                            <label class="custom-checkbox cursor-pointer relative w-5 h-5 block mx-auto">
                                <input type="checkbox" class="sr-only" onchange="toggleBreak('${id}')" ${isChecked ? 'checked' : ''}>
                                <div class="w-5 h-5 bg-black/40 border border-gray-600 rounded flex items-center justify-center transition hover:border-orange-500">
                                    <i class="fa-solid fa-check text-[10px] text-black" style="display: ${isChecked ? 'block' : 'none'};"></i>
                                </div>
                            </label>
                        </td>
                    </tr>
                `);
            });
        }

        // --- CHECKLIST + SQUADS ---
        function getStaffInSquad(squadKey) {
            const squad = SQUADS[squadKey];
            if (!squad) return [];
            let members = [];
            state.staff.forEach((person, idx) => {
                if (idx >= ROLES_DEF.length) return;
                const roleIdx = (idx + state.rotationOffset) % ROLES_DEF.length;
                if (squad.specificIndices.includes(roleIdx)) members.push(person);
            });
            return members;
        }

        function renderChecklist(day) {
            const container = document.getElementById('checklist-container');
            const sundayBtn = document.getElementById('sunday-checkout-btn');
            container.innerHTML = '';

            const createGroup = (title, itemsKey, squadKey=null) => {
                const items = state.checklistData[itemsKey];
                if (!items) return '';
                let headerExtra = '';
                if (squadKey) {
                    const members = getStaffInSquad(squadKey);
                    const squadInfo = SQUADS[squadKey];
                    headerExtra = `<div class="mt-2 p-2 bg-black/30 rounded border border-white/5">
                                    <p class="text-[9px] uppercase font-bold text-gray-400 mb-1">${squadInfo.name}</p>
                                    <div class="flex flex-wrap gap-2">${members.map(m => `<span class="text-[10px] px-2 py-0.5 rounded ${squadInfo.color} font-bold border border-current shadow-lg">${m}</span>`).join('')}</div>
                                   </div>`;
                }

                const itemsHtml = items.map((item,i) => {
                    const id = `${day}-${itemsKey}-${i}`;
                    const checked = !!state.checks[id];
                    return `<div class="flex items-center gap-3 p-3 bg-black/20 rounded hover:bg-black/30 transition group border border-transparent hover:border-white/5">
                                <label class="custom-checkbox cursor-pointer relative w-5 h-5 min-w-[1.25rem]">
                                    <input type="checkbox" class="sr-only" onchange="toggleCheck('${id}')" ${checked ? 'checked' : ''} ${document.body.classList.contains('mode-viewer') ? 'disabled' : ''}>
                                    <div class="w-5 h-5 bg-black/50 border border-gray-600 rounded flex items-center justify-center transition group-hover:border-orange-500">
                                        <i class="fa-solid fa-check text-[10px] text-black" style="display:${checked ? 'block' : 'none'};"></i>
                                    </div>
                                </label>
                                <span class="text-xs text-gray-300 flex-1 ${checked ? 'line-through text-gray-600' : ''}" contenteditable="true" onblur="updateChecklistItem('${itemsKey}', ${i}, this.innerText)">${escapeHtml(item)}</span>
                            </div>`;
                }).join('');
                return `<div class="glass-panel rounded-xl overflow-hidden">
                            <div class="bg-gradient-to-r from-orange-900/30 to-transparent p-3 border-b border-orange-500/10">
                                <div class="flex justify-between items-center">
                                    <h4 class="hand-font text-xl text-orange-200">${title}</h4>
                                    <span class="text-[9px] uppercase text-gray-500 font-bold tracking-wider">${items.length} itens</span>
                                </div>
                                ${headerExtra}
                            </div>
                            <div class="p-3 space-y-2">${itemsHtml}</div>
                        </div>`;
            };

            if (day === 'DOMINGO') {
                container.innerHTML += createGroup('Limpeza Pesada (Checkout Domingo)', 'domingo');
                sundayBtn.classList.remove('hidden');
                document.getElementById('checklist-header').classList.add('hidden');
            } else {
                sundayBtn.classList.add('hidden');
                document.getElementById('checklist-header').classList.remove('hidden');
                container.innerHTML += createGroup('1. Abertura', 'abertura');
                container.innerHTML += createGroup('2. Operação', 'operacao');
                container.innerHTML += createGroup('3. Fechamento: Estoque & Pesado (5 Pax)', 'fechamento_pesado', 'stock_team');
                container.innerHTML += createGroup('4. Fechamento: Finalização Bar (3 Pax)', 'fechamento_leve', 'bar_final_team');
            }
        }

        // --- REPORT ---
        function generateReport() {
            const day = document.getElementById('day-select').value;
            const now = new Date().toLocaleTimeString('pt-BR', {hour:'2-digit', minute:'2-digit'});

            let doneChecks = 0;
            let totalItems = 0;

            Object.keys(state.checks).forEach(k => { if (k.startsWith(day) && state.checks[k]) doneChecks++; });

            if (day === 'DOMINGO') totalItems = state.checklistData['domingo'].length;
            else totalItems = ['abertura','operacao','fechamento_pesado','fechamento_leve'].reduce((acc,k) => acc + (state.checklistData[k] ? state.checklistData[k].length : 0), 0);

            const percentage = Math.round((doneChecks / (totalItems || 1)) * 100);

            const txt = `🏁 CHECKOUT ${day} - BAR CENTRAL
⏰ Hora: ${now}

👥 Equipe: ${state.staff.join(', ')}

✅ Checklist: ${doneChecks}/${totalItems} (${percentage}%)
${percentage === 100 ? "🌟 Fechamento 100%!" : "⚠ Itens Pendentes"}

📊 Ocorrências:
${document.getElementById('feedback-text').value || "Nada reportado."}

⭐ Nota: ${state.currentRating}/10

👤 Responsável: ${state.staff[0] || "Líder"}`.trim();

            document.getElementById('report-preview').innerText = txt;
        }

        // --- ACTIONS ---
        function shareTaskScale() {
            const day = document.getElementById('day-select').value;
            if (day === 'DOMINGO') { alert("Domingo não possui escala fixa. Use o Checkout de Domingo."); return; }

            let msg = `📋 *ESCALA DE TAREFAS - ${day}*\n\n`;
            const stock = getStaffInSquad('stock_team').join(', ');
            msg += `📦 *Squad Estoque (Pesado):*\n${stock}\n_Puxar Estoque, Limpeza Geral, Lixos_\n\n`;
            const final = getStaffInSquad('bar_final_team').join(', ');
            msg += `🍸 *Squad Finalização Bar (Leve):*\n${final}\n_Bancadas, Utensílios, Detalhes_\n\n`;
            msg += `_Ver detalhes no sistema Motirô_`;
            window.open(`https://wa.me/?text=${encodeURIComponent(msg)}`, '_blank');
        }

        function sundayCheckout() {
            const day = document.getElementById('day-select').value;
            if (day !== 'DOMINGO') return;
            generateReport();
            const txt = document.getElementById('report-preview').innerText;
            const phone = state.managerPhone;
            if (confirm("Confirmar checkout de Domingo e enviar relatório?")) {
                if (phone) window.open(`https://wa.me/${phone}?text=${encodeURIComponent("🧹 *CHECKOUT DOMINGO*\n\n" + txt)}`, '_blank');
                else { navigator.clipboard.writeText(txt); alert("Relatório copiado!"); }
            }
        }

        function switchTab(tab) {
            ['escala','checklist','relatorio'].forEach(t => {
                const view = document.getElementById('view-'+t);
                const tabbtn = document.getElementById('tab-'+t);
                if (view) view.classList.add('hidden');
                if (tabbtn) tabbtn.className = "py-2 rounded-lg text-xs font-bold uppercase transition text-gray-400 hover:text-white";
            });
            const selView = document.getElementById('view-'+tab);
            const selTab = document.getElementById('tab-'+tab);
            if (selView) selView.classList.remove('hidden');
            if (selTab) selTab.className = "py-2 rounded-lg text-xs font-bold uppercase transition bg-orange-600 text-white shadow-lg";
            if (tab === 'relatorio') generateReport();
        }

        // --- smart rotate avoid repeat ---
        function smartRotateStaff() {
            if (!confirm("Girar posições e atualizar rodízio?")) return;
            const day = document.getElementById('day-select').value;
            const daysOrder = ['QUARTA','QUINTA','SEXTA','SABADO','DOMINGO'];
            const dayIndex = daysOrder.indexOf(day);
            const prevDay = dayIndex > 0 ? daysOrder[dayIndex-1] : daysOrder[daysOrder.length-1];

            const buildAssignments = (offset) => {
                const arr = new Array(ROLES_DEF.length).fill(null);
                state.staff.forEach((person, idx) => {
                    if (idx >= ROLES_DEF.length) return;
                    const roleIdx = (idx + offset) % ROLES_DEF.length;
                    arr[roleIdx] = person;
                });
                return arr;
            };

            const prevAssignments = state.assignments[prevDay] || [];
            let chosenOffset = null;
            for (let k=1;k<=ROLES_DEF.length;k++){
                const testOffset = (state.rotationOffset + k) % ROLES_DEF.length;
                const testAssign = buildAssignments(testOffset);
                let allDifferent = true;
                for (let r=0;r<ROLES_DEF.length;r++){
                    if (!prevAssignments[r]) continue;
                    if (testAssign[r] === prevAssignments[r]) { allDifferent = false; break; }
                }
                if (allDifferent) { chosenOffset = testOffset; break; }
            }
            if (chosenOffset === null) chosenOffset = (state.rotationOffset + 1) % ROLES_DEF.length;
            state.rotationOffset = chosenOffset;
            save(); renderAll(); alert("Posições atualizadas (tentativa de evitar repetições do dia anterior).");
        }

        function toggleCheck(id) { state.checks[id] = !state.checks[id]; save(); renderAll(); }
        function toggleBreak(id) { state.breaksDone[id] = !state.breaksDone[id]; save(); const day = document.getElementById('day-select').value; renderBreaks(day); }
        function updateChecklistItem(key,index,newText){ state.checklistData[key][index] = newText.trim(); save(); }
        function updateRoleTitle(index,newTitle){ ROLES_DEF[index].title = newTitle.trim(); save(); renderAll(); }
        function resetChecks(){ if(confirm("Limpar todos os checks deste dia?")){ const day = document.getElementById('day-select').value; Object.keys(state.checks).forEach(k=>{ if(k.startsWith(day)) delete state.checks[k]; }); save(); renderAll(); } }

        function copyReport(){ const txt = document.getElementById('report-preview').innerText; const phone = state.managerPhone; if(phone) window.open(`https://wa.me/${phone}?text=${encodeURIComponent(txt)}`,'_blank'); else { navigator.clipboard.writeText(txt); alert('Copiado!'); } }
        function save(){ try{ localStorage.setItem('motiro_v10_state', JSON.stringify(state)); }catch(e){console.warn('save failed',e);} }

        // Modals & helpers
        function openShareModal(){ const url = window.location.href.split('?')[0]; document.getElementById('link-admin').value = `${url}?mode=admin`; document.getElementById('link-staff').value = `${url}?mode=viewer`; document.getElementById('modal-share').classList.remove('hidden'); }
        function openStaffModal(){ const list = document.getElementById('staff-editor-list'); list.innerHTML = state.staff.map((s,i)=> `<div class="flex justify-between bg-white/5 p-2 rounded mb-1 border border-white/5"><span class="text-white text-sm">${s}</span><button onclick="removeStaff(${i})" class="text-red-400 font-bold px-2 hover:text-red-300">×</button></div>`).join(''); document.getElementById('modal-staff').classList.remove('hidden'); }
        function addStaff(){ const name = (document.getElementById('new-staff-name')||{}).value || ''; if(name.trim()){ state.staff.push(name.trim()); (document.getElementById('new-staff-name')||{}).value=''; openStaffModal(); save(); renderAll(); } }
        function removeStaff(i){ state.staff.splice(i,1); openStaffModal(); save(); renderAll(); }
        function saveStaffConfig(){ closeModal('modal-staff'); }
        function openConfigModal(){ document.getElementById('config-phone').value = state.managerPhone || ''; document.getElementById('modal-config').classList.remove('hidden'); }
        function saveConfig(){ state.managerPhone = (document.getElementById('config-phone')||{}).value.replace(/\D/g,''); save(); closeModal('modal-config'); }
        function closeModal(id){ document.getElementById(id).classList.add('hidden'); }
        function copyLink(id){ const el = document.getElementById(id); el.select(); document.execCommand('copy'); alert('Link copiado!'); }
        function shareIndividual(person, role, day){ const msg = `🌿 *ESCALA MOTIRÔ* 🌿\n\n👤 *${person}*\n📅 ${day}\n📍 Função: *${role}*\n\n✅ Verifique sua Escala de Tarefas no App.\n\nBom trabalho!`; window.open(`https://wa.me/?text=${encodeURIComponent(msg)}`,'_blank'); }

        // Rating
        function renderRatingButtons(){ const container = document.getElementById('rating-stars'); let html=''; for(let i=0;i<=10;i++){ let color = i<5 ? 'hover:bg-red-500' : (i<8 ? 'hover:bg-yellow-500' : 'hover:bg-green-500'); html += `<button onclick="setRate(${i}, this)" class="rate-btn flex-1 h-8 rounded bg-white/5 text-[10px] font-bold text-gray-400 border border-white/5 transition ${color}">${i}</button>`; } container.innerHTML = html; }
        function setRate(val, btn){ state.currentRating=val; document.querySelectorAll('.rate-btn').forEach(b=>b.classList.remove('bg-green-600','text-white','scale-110')); btn.classList.add('bg-green-600','text-white','scale-110'); }
        function sendFeedback(){ document.getElementById('tab-relatorio').click(); setTimeout(()=>copyReport(),500); }

        // helpers
        function escapeHtml(text){ return String(text).replace(/[&<>"']/g, function(m){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]; }); }

        // render schedule initially and on load
        window.addEventListener('load', init);
    </script>
</body>
</html>
