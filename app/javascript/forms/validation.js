// Client-side form validation using Bootstrap's validation styles.
// See https://getbootstrap.com/docs/5.3/forms/validation/
//
// Opt in by adding the `needs-validation` class and `novalidate` attribute to a form.
// Invalid forms are not submitted; instead every invalid field is marked and gets
// a message beneath it, so the user doesn't lose what they already filled in.

const FEEDBACK_CLASS = 'invalid-feedback';
const CLIENT_FEEDBACK_ATTRIBUTE = 'data-client-feedback';

function validationMessage(field) {
  const { validity } = field;

  if (validity.customError) return field.validationMessage;
  if (validity.valueMissing) return 'Dit veld is verplicht';
  if (validity.typeMismatch && field.type === 'email') return 'Vul een geldig e-mailadres in';
  if (validity.badInput || (validity.typeMismatch && field.type === 'number')) return 'Vul een geldige waarde in';
  if (validity.rangeOverflow) return `De waarde mag niet hoger zijn dan ${field.max}`;
  if (validity.rangeUnderflow) return `De waarde mag niet lager zijn dan ${field.min}`;
  if (validity.tooShort) return `Vul minimaal ${field.minLength} tekens in`;
  if (validity.tooLong) return `Vul maximaal ${field.maxLength} tekens in`;

  return field.validationMessage;
}

// Bootstrap only shows `.invalid-feedback` when it is a sibling following the field.
function feedbackElementFor(field) {
  let sibling = field.nextElementSibling;
  while (sibling) {
    if (sibling.classList.contains(FEEDBACK_CLASS)) return sibling;
    sibling = sibling.nextElementSibling;
  }

  const feedback = document.createElement('div');
  feedback.className = FEEDBACK_CLASS;
  feedback.setAttribute(CLIENT_FEEDBACK_ATTRIBUTE, '');
  field.insertAdjacentElement('afterend', feedback);
  return feedback;
}

function updateFeedback(field) {
  if (!field.willValidate || field.validity.valid) return;

  feedbackElementFor(field).textContent = validationMessage(field);
}

function validatableFields(form) {
  return Array.from(form.elements).filter(field => field.willValidate);
}

function handleSubmit(event) {
  const form = event.target;
  if (!(form instanceof HTMLFormElement) || !form.classList.contains('needs-validation')) return;

  validatableFields(form).forEach(updateFeedback);
  form.classList.add('was-validated');

  if (!form.checkValidity()) {
    event.preventDefault();

    const firstInvalid = validatableFields(form).find(field => !field.validity.valid && field.offsetParent !== null);
    if (firstInvalid) firstInvalid.focus();
  }
}

// Keep messages in sync while the user corrects the form. Deferred, so Vue components
// can update a field's custom validity before the message is read.
function handleInput(event) {
  const field = event.target;
  if (!field.form || !field.form.classList.contains('was-validated')) return;

  setTimeout(() => updateFeedback(field), 0);
}

// Reset the validation state when a modal is closed, so it opens clean next time
function handleModalHidden(event) {
  event.target.querySelectorAll('form.needs-validation.was-validated').forEach((form) => {
    form.classList.remove('was-validated');
    form.querySelectorAll(`[${CLIENT_FEEDBACK_ATTRIBUTE}]`).forEach(feedback => feedback.remove());
  });
}

// Listeners are registered on the document (capture phase), because Vue replaces the
// form elements inside the modals when it mounts, and Turbo swaps the body on navigation.
// Turbo skips submits that are default-prevented, so invalid forms are never sent.
export function setupFormValidation() {
  document.addEventListener('submit', handleSubmit, true);
  document.addEventListener('input', handleInput, true);
  document.addEventListener('change', handleInput, true);
  document.addEventListener('hidden.bs.modal', handleModalHidden);
}
