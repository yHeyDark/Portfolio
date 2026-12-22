/* Catálogo e sacola do Grão & Brasa. A sacola fica salva só neste navegador. */
const CAFES = {
  mantiqueira: { nome: 'Mantiqueira', local: 'Minas Gerais', altitude: '1.400 m', preco: 54, frase: 'Natural, doce e redondo. O café do dia a dia que nunca cansa.', notas: ['Caramelo', 'Avelã', 'Laranja'],
    processo: 'Natural, seco em terreiro suspenso', variedade: 'Catuaí amarelo', torra: 'Média', colheita: 'Julho de 2026', metodo: 'coado',
    perfil: { Doçura: [5, 'alta'], Acidez: [2, 'baixa'], Corpo: [4, 'cheio'], Final: [3, 'médio'] },
    historia: 'O fruto seca inteiro, com a polpa. O açúcar passa devagar para o grão, e é daí que vem o caramelo.',
    arte: '<rect width="300" height="210" fill="#d9a066"/><circle cx="230" cy="60" r="26" fill="#f4ecdf" opacity=".8"/><path d="M0 150 Q75 90 150 130 T300 110 V210 H0Z" fill="#b5713f"/><path d="M0 175 Q90 140 170 165 T300 150 V210 H0Z" fill="#5b6b3a"/>' },
  chapada: { nome: 'Chapada', local: 'Bahia', altitude: '1.200 m', preco: 68, frase: 'Fermentação anaeróbica com acidez vibrante e final longo.', notas: ['Frutas vermelhas', 'Vinho', 'Cacau'],
    processo: 'Fermentação sem oxigênio por 72 horas', variedade: 'Catucaí vermelho', torra: 'Média clara', colheita: 'Agosto de 2026', metodo: 'aeropress',
    perfil: { Doçura: [3, 'média'], Acidez: [5, 'alta'], Corpo: [3, 'médio'], Final: [5, 'longo'] },
    historia: 'Os frutos fermentam em tanques fechados antes de secar. É o café mais ousado da casa, e o que mais divide opiniões.',
    arte: '<rect width="300" height="210" fill="#8a4a3a"/><circle cx="70" cy="45" r="18" fill="#e8875f"/><path d="M0 120 L60 70 L110 110 L170 50 L240 105 L300 80 V210 H0Z" fill="#5e2e25"/><path d="M0 170 Q100 130 200 160 T300 150 V210 H0Z" fill="#2a1a12"/>' },
  caparao: { nome: 'Caparaó', local: 'Espírito Santo', altitude: '1.100 m', preco: 62, frase: 'Lavado, floral e delicado. Brilha no coado e na prensa.', notas: ['Jasmim', 'Mel', 'Pêssego'],
    processo: 'Lavado, com secagem lenta à sombra', variedade: 'Caparaó amarelo', torra: 'Clara', colheita: 'Setembro de 2026', metodo: 'coado',
    perfil: { Doçura: [4, 'alta'], Acidez: [4, 'média para alta'], Corpo: [2, 'leve'], Final: [3, 'médio'] },
    historia: 'A polpa sai logo depois da colheita. Sem ela, o que aparece na xícara é o perfume do próprio grão.',
    arte: '<rect width="300" height="210" fill="#a9b58a"/><g fill="#f4ecdf" opacity=".85"><circle cx="150" cy="62" r="5"/><circle cx="120" cy="76" r="4"/><circle cx="180" cy="78" r="4"/></g><path d="M0 140 Q150 60 300 140 V210 H0Z" fill="#5b6b3a"/><path d="M0 180 Q150 130 300 180 V210 H0Z" fill="#3c4826"/>' }
};
const PESOS = { 250: 1, 500: 1.85, 1000: 3.5 };
const MOAGENS = { graos: 'Em grãos', coado: 'Moído para coado', prensa: 'Moído para prensa', espresso: 'Moído para espresso' };
const precoDe = i => Math.round(CAFES[i.id].preco * PESOS[i.peso]);
const reais = v => 'R$ ' + v.toLocaleString('pt-BR');
const pesoTxt = p => +p === 1000 ? '1 kg' : p + ' g';

const Sacola = {
  itens: [],
  ler() { try { const d = JSON.parse(localStorage.getItem('grao-sacola')); this.itens = Array.isArray(d) ? d.filter(i => CAFES[i.id] && PESOS[i.peso] && MOAGENS[i.moagem] && i.qtd > 0) : []; } catch { this.itens = []; } this.contar(); },
  gravar() { try { localStorage.setItem('grao-sacola', JSON.stringify(this.itens)); } catch {} this.contar(); },
  contar() { const n = this.itens.reduce((s, i) => s + i.qtd, 0); document.querySelectorAll('.cart-count').forEach(e => e.textContent = n); document.querySelectorAll('[data-sacola]').forEach(e => e.setAttribute('aria-label', `Sacola, ${n} ${n === 1 ? 'item' : 'itens'}`)); },
  somar(id, peso = 250, moagem = 'graos', qtd = 1) { const j = this.itens.find(i => i.id === id && +i.peso === +peso && i.moagem === moagem); j ? j.qtd = Math.min(20, j.qtd + qtd) : this.itens.push({ id, peso: +peso, moagem, qtd }); this.gravar(); },
  subtotal() { return this.itens.reduce((s, i) => s + precoDe(i) * i.qtd, 0); }
};
Sacola.ler();
addEventListener('storage', () => Sacola.ler());

let avisoT;
function toast(msg) { const el = document.getElementById('toast'); el.textContent = msg; el.classList.add('show'); clearTimeout(avisoT); avisoT = setTimeout(() => el.classList.remove('show'), 2600); }

const menuBtn = document.getElementById('menuBtn'), links = document.getElementById('links');
menuBtn.onclick = () => menuBtn.setAttribute('aria-expanded', links.classList.toggle('open'));
links.querySelectorAll('a').forEach(a => a.addEventListener('click', () => { links.classList.remove('open'); menuBtn.setAttribute('aria-expanded', false); }));
