(function () {
  var form = document.getElementById('contact-form');
  var sent = document.getElementById('contact-sent');
  var submit = form.querySelector('[type="submit"]');
  var params = new URLSearchParams(window.location.search);

  // FormSubmit returns people here after a successful send.
  if (params.get('submitted') === 'true') {
    form.hidden = true;
    sent.hidden = false;
    return;
  }

  // Product pages link here with ?topic=<product name>.
  var topic = params.get('topic');
  Array.prototype.forEach.call(form.elements.product.options, function (option) {
    if (topic && option.value === topic) option.selected = true;
  });

  var fields = ['name', 'email', 'product', 'message'].map(function (id) { return document.getElementById(id); });

  function check(field) {
    var ok = field.value.trim() !== '' && field.validity.valid;
    field.setAttribute('aria-invalid', String(!ok));
    document.getElementById(field.id + '-error').hidden = ok;
    return ok;
  }

  form.noValidate = true;
  fields.forEach(function (field) {
    field.addEventListener('change', function () { check(field); });
  });
  form.addEventListener('submit', function (e) {
    var invalid = fields.filter(function (field) { return !check(field); });
    if (invalid.length) {
      e.preventDefault();
      invalid[0].focus();
      return;
    }
    submit.disabled = true;
    submit.textContent = 'Sending…';
  });
  // Restore the button if someone comes back with the browser's back button.
  window.addEventListener('pageshow', function () {
    submit.disabled = false;
    submit.textContent = 'Send message';
  });
})();
