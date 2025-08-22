import { LightningElement, api } from 'lwc';

export default class DocumentUploaderEditor extends LightningElement {
     @api value;

  handleUploadFinished(event) {
    const uploadedFiles = Array.from(event.target.files); 

        uploadedFiles.forEach(file => {
            const reader = new FileReader();
            reader.onload = () => {
                const base64 = reader.result.split(',')[1];
                this.dispatchEvent(new CustomEvent('valuechange', {
                    detail: {
                        fileName: file.name,
                        base64Content: base64
                    }
                }));
            };
            reader.readAsDataURL(file)
    });
  }
    
}
