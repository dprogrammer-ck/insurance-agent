import { LightningElement, api, track } from 'lwc';

export default class Step3VehicleInfo extends LightningElement {
  @api formData;
  @track localData = {
    descriptionOfDamage: '',
    currentVehicleLocation: ''
  };

  connectedCallback() {
    // Clone initial formData into localData
    this.localData = { ...this.localData,...this.formData };
  }

  handleChange(event) {
    const { name, value } = event.target;
    this.localData[name] = value;
  }

  validateInputs() {
    let isValid = true;
    const inputs = this.template.querySelectorAll('lightning-input, lightning-textarea');

    inputs.forEach((input) => {
      input.setCustomValidity('');
      if (!input.checkValidity()) {
        input.reportValidity();
        isValid = false;
      }
    });

    // You can plug in more custom validations here if needed

    return isValid;
  }

  handleNext() {
    if (this.validateInputs()) {
      this.dispatchEvent(new CustomEvent('next', {
        detail: this.localData
      }));
    }
  }

  handlePrev() {
    this.dispatchEvent(new CustomEvent('prev', {
      detail: this.localData // send back data when navigating back
    }));
  }
}
