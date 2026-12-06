(function () {
  var buttons = document.querySelectorAll('.tab-btn');
  var panels  = document.querySelectorAll('.tab-panel');

  function activate(id) {
    buttons.forEach(function (b) {
      b.classList.toggle('active', b.dataset.target === id);
    });
    panels.forEach(function (p) {
      p.classList.toggle('active', p.id === id);
    });
    history.replaceState(null, '', '#' + id);   // garde l'onglet au rechargement
  }

  buttons.forEach(function (b) {
    b.addEventListener('click', function () { activate(b.dataset.target); });
  });

  // Navigation au clavier : flèches gauche / droite sur la barre d'onglets
  document.addEventListener('keydown', function (e) {
    if (e.key !== 'ArrowRight' && e.key !== 'ArrowLeft') return;
    var list = Array.prototype.slice.call(buttons);
    var i = list.findIndex(function (b) { return b.classList.contains('active'); });
    var next = e.key === 'ArrowRight' ? (i + 1) % list.length
                                      : (i - 1 + list.length) % list.length;
    activate(list[next].dataset.target);
    list[next].focus();
  });

  // Ouvre l'onglet indiqué dans l'URL (ex. dashboard.html#tab-2)
  var initial = location.hash.replace('#', '');
  if (initial && document.getElementById(initial)) activate(initial);
})();
