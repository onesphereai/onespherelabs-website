(function () {
  var nav = document.getElementById('nav');
  var menuButton = document.querySelector('.menu-button');
  var toggle = document.querySelector('.nav__toggle');
  var products = document.getElementById('nav-products');

  function setProducts(open) {
    toggle.setAttribute('aria-expanded', String(open));
    products.hidden = !open;
  }
  function setMenu(open) {
    menuButton.setAttribute('aria-expanded', String(open));
    menuButton.textContent = open ? 'Close' : 'Menu';
    nav.classList.toggle('is-open', open);
  }
  function isOpen(button) { return button.getAttribute('aria-expanded') === 'true'; }

  setProducts(false);
  toggle.addEventListener('click', function () { setProducts(!isOpen(toggle)); });
  menuButton.addEventListener('click', function () { setMenu(!isOpen(menuButton)); });

  document.addEventListener('click', function (e) {
    if (!e.target.closest('.nav__group')) setProducts(false);
  });
  toggle.parentElement.addEventListener('focusout', function (e) {
    if (e.relatedTarget && !e.currentTarget.contains(e.relatedTarget)) setProducts(false);
  });
  document.addEventListener('keydown', function (e) {
    if (e.key !== 'Escape') return;
    if (isOpen(toggle)) { setProducts(false); toggle.focus(); }
    else if (isOpen(menuButton)) { setMenu(false); menuButton.focus(); }
  });
})();
