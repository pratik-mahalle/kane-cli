// Planted bug for the demo: the listener is bound to an id that does not exist,
// so clicking the button does nothing. Unit-free, lint-clean, and "looks done".
const button = document.getElementById('signup-btn');
if (button) {
  button.addEventListener('click', () => {
    const email = document.getElementById('email').value;
    document.getElementById('result').textContent = `Welcome, ${email}`;
  });
}
