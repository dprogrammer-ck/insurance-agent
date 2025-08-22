import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import stageFilesInvokePromptAndCleanup from '@salesforce/apex/PromptBuilderStagingService.stageFilesInvokePromptAndCleanup';
export default class Step4ReviewSubmit extends LightningElement {
  _claimData;

  @track uploadedFiles = [];
  @track assessment = null;
  @track isLoading = false;

  @api
  set claimData(value) {
    this._claimData = { ...value };
    this.uploadedFiles = value?.claimDocuments || [];
    console.log('✅ Step4 received claimData:', JSON.stringify(this._claimData));
  }

  get claimData() {
    return this._claimData;
  }

  get submitDisabled() {
    const data = this.claimData || {};
    const required = data.incidentDescription && data.incidentDate && data.incidentLocation;
    const categoryCheck = data.incidentCategory !== 'Fire' || (data.incidentCategory === 'Fire' && data.incidentSourceFire);
    return !(required && categoryCheck);
  }

  async handleUploadFinished(event) {
    const files = event.detail.files || [];

    this.uploadedFiles = files.map(file => ({
      fileName: file.name,
      contentVersionId: file.documentId,
      previewUrl: `/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=${file.documentId}`
    }));

    await this.fetchAssessment();
  }

  async fetchAssessment() {
    this.isLoading = true;
    this.assessment = null;
    try {
      const response = await stageFilesInvokePromptAndCleanup({
        contentVersionIds: this.uploadedFiles.map(f => f.contentVersionId)
      });
      this.assessment = response;
      console.log('🧠 Assessment:', response);
    } catch (error) {
      console.error('❌ Error getting assessment:', error);
      this.showToast('Error', 'Could not retrieve vehicle condition.', 'error');
    } finally {
      this.isLoading = false;
    }
  }


  handlePrev() {
    this.dispatchEvent(new CustomEvent('prev', {
      detail: {
        uploadedFiles: this.uploadedFiles
      }
    }));
  }

  handleSubmit(event) {
    event.preventDefault();

    if (this.submitDisabled) {
      this.showToast('Error', 'Please complete all required fields before submitting.', 'error');
      return;
    }

    const payload = {
      ...this.claimData,
      claimDocuments: this.uploadedFiles,
      isVehicleDrivable: this.assessment?.isVehicleDrivable?.toUpperCase(),
      severityOfDamage: this.assessment?.severityOfDamage?.toUpperCase()
    };

    this.dispatchEvent(new CustomEvent('submit', {
      detail: payload
    }));

    this.showToast('Success', 'Claim submitted successfully!', 'success');
  }

  showToast(title, message, variant) {
    this.dispatchEvent(
      new ShowToastEvent({
        title,
        message,
        variant
      })
    );
  }
}
