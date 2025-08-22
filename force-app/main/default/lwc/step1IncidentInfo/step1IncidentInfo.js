import { LightningElement, track, api } from 'lwc';

export default class Step1IncidentInfo extends LightningElement {
  @api formData = {};

  @track localData = {
    incidentDescription: '',
    incidentCategory: '',
    incidentDate: '',
    incidentTime: '',
    incidentSourceFire: '',
    incidentLocation: ''
  };

  @track showIncidentSourceFire = false;

  categoryOptions = [
    { label: 'Accident', value: 'Accident' },
    { label: 'Fire', value: 'Fire' },
    { label: 'Theft', value: 'Theft' },
    { label: 'Other', value: 'Other' }
  ];

  @track decoratedCategoryOptions = [];

  connectedCallback() {
    if (this.formData) {
      this.localData = { ...this.localData, ...this.formData };
    }
    this.decorateOptions();
  }

  iconMap = {
  Accident: 'utility:incident',
  Fire: 'utility:warning',
  Theft: 'utility:lock',
  Other: 'utility:question'
};

decorateOptions() {
  this.decoratedCategoryOptions = this.categoryOptions.map(opt => {
    const isSelected = this.localData.incidentCategory === opt.value;
    return {
      ...opt,
      icon: this.iconMap[opt.value] || 'utility:record',
      class: `selectable-card slds-box slds-box_border slds-text-align_center ${isSelected ? 'selected' : ''}`
    };
  });
}
get maxDate() {
  return new Date().toISOString().split('T')[0];
}



  handleChange(event) {
    const { name, value } = event.target;
    this.localData[name] = value;
  }

  handleCardSelect(event) {
    const selected = event.currentTarget.dataset.value;
    this.localData.incidentCategory = selected;
    this.showIncidentSourceFire = false;
    this.decorateOptions(); // Refresh styles

    

    if(selected === 'Fire'){
      this.showIncidentSourceFire = true;
    }
    // Clear custom validity for fire source if needed
    const fireSource = this.template.querySelector('[data-id="incidentSourceFire"]');
    if (selected !== 'Fire' && fireSource) {
      fireSource.setCustomValidity('');
      fireSource.reportValidity();
    }
  }

  validateInputs() {
    const inputs = this.template.querySelectorAll('lightning-input');
    let isValid = true;

    inputs.forEach((input) => {
      input.setCustomValidity('');
      if (!input.checkValidity()) {
        input.reportValidity();
        isValid = false;
      }
    });

    const dateInput = this.template.querySelector('[data-id="incidentDate"]');
    const selectedDate = new Date(this.localData.incidentDate);
    const today = new Date();
    today.setHours(0, 0, 0, 0); // Normalize to 00:00:00

    if (selectedDate > today) {
      if (dateInput) {
        dateInput.setCustomValidity('Incident date cannot be in the future.');
        dateInput.reportValidity();
      }
      isValid = false;
    } else if (dateInput) {
      dateInput.setCustomValidity('');
      dateInput.reportValidity();
    }

    // Manual validation for card-based selection
    if (!this.localData.incidentCategory) {
      isValid = false;
      // Optional: add a toast or red border effect
    }

    // Special fire source validation
    const fireSource = this.template.querySelector('[data-id="incidentSourceFire"]');
    if (this.localData.incidentCategory === 'Fire') {
      if (!this.localData.incidentSourceFire || this.localData.incidentSourceFire.trim() === '') {
        if (fireSource) {
          fireSource.setCustomValidity('Please specify the source of fire.');
          fireSource.reportValidity();
        }
        isValid = false;
      } else if (fireSource) {
        fireSource.setCustomValidity('');
        fireSource.reportValidity();
      }
    }

    return isValid;
  }

  handleNext() {
    if (this.validateInputs()) {
      this.dispatchEvent(new CustomEvent('next', {
        detail: this.localData
      }));
    }
  }
}
