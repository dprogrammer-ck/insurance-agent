public with sharing class DocumentUploadActionController {
    
    public class DocumentInputWrapper {
        @InvocableVariable(label='Files' description='Files to upload')
        public ClaimDocument files;
    }

    public class ClaimDocument {
        @InvocableVariable(label='File Name')
        public String fileName;
        @InvocableVariable(label='Content Base64')
        public String base64Content;
    }

    public class UploadResponse {
        @InvocableVariable(label='Response')
        public String response;
    }
    

    @InvocableMethod(label='Upload Documents')
    public static List<UploadResponse> upload(List<DocumentInputWrapper> inputs) {
        List<UploadResponse> results = new List<UploadResponse>();
        for (DocumentInputWrapper input : inputs) {

            UploadResponse result = new UploadResponse();
            ClaimDocument sf = input.files;
            String response = '';
            response = sf.fileName;
            try {
                ContentVersion cv = new ContentVersion(
                    Title = sf.fileName,
                    PathOnClient = sf.fileName,
                    VersionData = EncodingUtil.base64Decode(sf.base64Content)
                );
                insert cv;

            
            } catch (Exception e) {
                response = e.getMessage();
            }
            result.response = response;
            results.add(result);
        }
        
        return results;
    }
}
