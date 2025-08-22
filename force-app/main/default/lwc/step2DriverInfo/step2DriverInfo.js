import { LightningElement, api, track } from 'lwc';
import getDrivers from '@salesforce/apex/ClaimHandler.getDrivers';

export default class Step2DriverInfo extends LightningElement {
  @api formData;
  @track localData = {
    driverAccountId: null,
    isOtherDriver: false,
    otherDriverFirstName: '',
    otherDriverLastName: '',
    isDriverInjured: '',
    driverInjuryDescription: ''
  };

  @track drivers = [];

  injuryOptions = [
    { label: 'Yes', value: 'Yes' },
    { label: 'No', value: 'No' }
  ];

  get isInjuryVisible() {
    return this.localData.isDriverInjured === 'Yes';
  }

  connectedCallback() {
    this.localData = { ...this.localData, ...this.formData };
    this.loadDrivers();
  }

  async loadDrivers() {
    try {
      const result = await getDrivers({ insurancePolicyId: this.formData.insurancePolicyId });
      this.drivers = result.map(driver => ({
        id: driver.id, // keep id
        label: `${driver.firstName} ${driver.lastName}`,
        className: this.getCardClass(driver.id, this.localData.driverAccountId)
      }));
    } catch (err) {
      console.error('Error fetching drivers:', err);
    }
  }

  getCardClass(driverId, selectedId) {
    return `driver-card slds-box slds-box_x-small slds-box_link slds-theme_default ${driverId === selectedId ? 'driver-card-selected' : ''}`;
  }

  handleDriverSelect(event) {
    const selectedId = event.currentTarget.dataset.id;
    this.localData.driverAccountId = selectedId;
    this.localData.isOtherDriver = false; // clear other driver toggle

    this.drivers = this.drivers.map(driver => ({
      ...driver,
      className: this.getCardClass(driver.id, selectedId)
    }));
  }

  handleChange(event) {
    const { name, type, checked, value } = event.target;
    this.localData[name] = type === 'checkbox' ? checked : value;

    // If "Other Driver" is checked → clear driverAccountId
    if (name === 'isOtherDriver' && checked) {
      this.localData.driverAccountId = null;
      this.drivers = this.drivers.map(driver => ({
        ...driver,
        className: this.getCardClass(driver.id, null)
      }));
    }
  }

  validateInputs() {
    let isValid = true;
    const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea');

    inputs.forEach(input => {
      input.setCustomValidity('');
      if (!input.checkValidity()) {
        input.reportValidity();
        isValid = false;
      }
    });

    if (this.localData.isOtherDriver) {
      const first = this.template.querySelector('[data-id="otherDriverFirstName"]');
      const last = this.template.querySelector('[data-id="otherDriverLastName"]');

      if (first && !first.value) {
        first.setCustomValidity('Please enter first name of the other driver.');
        first.reportValidity();
        isValid = false;
      }

      if (last && !last.value) {
        last.setCustomValidity('Please enter last name of the other driver.');
        last.reportValidity();
        isValid = false;
      }
    }

    if (this.localData.isDriverInjured === 'Yes') {
      const desc = this.template.querySelector('[data-id="driverInjuryDescription"]');
      if (desc && !desc.value) {
        desc.setCustomValidity('Please describe the injury.');
        desc.reportValidity();
        isValid = false;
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

  handlePrev() {
    this.dispatchEvent(new CustomEvent('prev'));
  }
}
