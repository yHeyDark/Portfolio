(() => {
  const verbos = { remedio: 'Tomei', treino: 'Treinei', refeicao: 'Comi', agua: 'Bebi', consulta: 'Fui' };
  const corpo = document.getElementById('linhas');
  const contagem = document.getElementById('contagem');
  const limpar = document.getElementById('limpar');
  const dataHoje = document.getElementById('data-hoje');
  if (!corpo) return;

  try {
    const txt = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: 'numeric', month: 'long' }).format(new Date());
    dataHoje.textContent = txt.charAt(0).toUpperCase() + txt.slice(1);
  } catch (e) { /* mantém a data fixa */ }

  const linhas = [...corpo.querySelectorAll('tr')];
  const inicial = linhas.map(l => l.dataset.feito || '');

  const agora = () => {
    const d = new Date();
    return String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0');
  };

  const nome = l => l.querySelector('.nome').textContent;

  function carimbo(l, hora, animar) {
    const s = document.createElement('span');
    s.className = 'carimbo' + (animar ? ' pousa' : '');
    s.style.setProperty('--r', (Math.random() * 14 - 9).toFixed(1) + 'deg');
    s.innerHTML = '<b>' + verbos[l.dataset.tipo] + '</b><small>' + hora + '</small>';
    s.setAttribute('aria-label', verbos[l.dataset.tipo] + ' às ' + hora);
    return s;
  }

  function desenhar(animarLinha) {
    let proximoMarcado = false;
    let feitos = 0;
    linhas.forEach(l => {
      const acao = l.querySelector('.acao');
      const feito = l.dataset.feito;
      l.classList.remove('proximo', 'feito');
      if (feito) {
        feitos++;
        l.classList.add('feito');
        if (!acao.querySelector('.carimbo') || l === animarLinha) {
          acao.replaceChildren(carimbo(l, feito, l === animarLinha));
        }
        return;
      }
      const ehProximo = !proximoMarcado;
      proximoMarcado = true;
      if (ehProximo) l.classList.add('proximo');
      const b = document.createElement('button');
      b.type = 'button';
      b.className = ehProximo ? 'btn' : 'btn btn-carimbar-mini';
      b.innerHTML = (ehProximo ? '<svg class="icone" aria-hidden="true"><use href="#i-carimbo"/></svg>' : '') + 'Carimbar';
      b.setAttribute('aria-label', 'Carimbar ' + nome(l));
      b.addEventListener('click', () => {
        l.dataset.feito = agora();
        desenhar(l);
        const prox = corpo.querySelector('tr.proximo .btn');
        if (prox) prox.focus({ preventScroll: true });
        else limpar.focus({ preventScroll: true });
      });
      acao.replaceChildren(b);
    });
    contagem.textContent = feitos === linhas.length
      ? 'Dia completo: 6 de 6 carimbados'
      : feitos + ' de ' + linhas.length + ' carimbados';
  }

  limpar.addEventListener('click', () => {
    linhas.forEach((l, i) => {
      if (inicial[i]) l.dataset.feito = inicial[i]; else delete l.dataset.feito;
      l.querySelector('.acao').replaceChildren();
    });
    desenhar();
  });

  desenhar();
})();
