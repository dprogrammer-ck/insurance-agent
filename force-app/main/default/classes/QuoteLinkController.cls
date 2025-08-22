/**
 * @description       : this class is used to generate quote Pdf Document Links
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 21-07-2025
 * @last modified by  : Debmallya Pathak
**/
public without sharing class QuoteLinkController {


   
    /**
     * @description       : this class is used initialize the QuoteId as Request 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-07-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class QuoteLinkRequest {
        @InvocableVariable(required=true)
        public Id quoteId;
    }

    /**
     * @description       : this class is used to send as response that contains the publicLink of the Quote Document
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-07-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class QuoteLinkResponse {
        @InvocableVariable
        public QuoteLinkDownloadWrapper link;

         /**
        * @description this constructor is used to initilize public share url
        * @author Debmallya Pathak | 06-06-2025 
        * @param link
        **/
        public QuoteLinkResponse(QuoteLinkDownloadWrapper link) {
            this.link =link;
        }
    }

    /**
    * @description this method is used to generate Quote PDF Document Links
    * @author Debmallya Pathak | 06-06-2025 
    * @param requests 
    * @return List<QuoteLinkResponse> 
    **/
    @InvocableMethod(label='Get Public Quote PDF Download Links')
    public static List<QuoteLinkResponse> getLinks(List<QuoteLinkRequest> requests) {
        List<QuoteLinkResponse> responses = new List<QuoteLinkResponse>();
        QuoteLinkDownloadWrapper linkWrapper;
        if (requests == null || requests.isEmpty()) {
            return responses;
        }

        Id quoteId = requests[0].quoteId;

        try {
            Quote quote = [SELECT Id, 
                                    Name 
                                    FROM Quote 
                                    WHERE Id = :quoteId 
                                    WITH SECURITY_ENFORCED
                                    LIMIT 1];

            // Step 2: Find latest ContentVersion whose Title starts with the Quote Name (auto-generated via QuoteDocument)
            List<ContentVersion> versions = [
                SELECT Id, 
                        Title, 
                        ContentDocumentId
                FROM ContentVersion
                WHERE Title LIKE :quote.Name + '_V%' 
                AND IsLatest = true
                WITH SECURITY_ENFORCED
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];

            if (versions.isEmpty()) {
                linkWrapper = new QuoteLinkDownloadWrapper(null, quote.Name);
                linkWrapper.quoteName = quote.Name;
                linkWrapper.publicUrl = null;
                responses.add(new QuoteLinkResponse(linkWrapper));
                return responses;
            }

            ContentVersion latestCV = versions[0];

            // Step 3: Link the ContentDocument to the Quote record if not already linked
            List<ContentDocumentLink> existingLinks = [
                SELECT Id
                FROM ContentDocumentLink
                WHERE ContentDocumentId = :latestCV.ContentDocumentId
                AND LinkedEntityId = :quoteId
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];

            if (existingLinks.isEmpty() && Schema.SObjectType.ContentDocumentLink.isCreateable()) {
                insert new ContentDocumentLink(
                    ContentDocumentId = latestCV.ContentDocumentId,
                    ShareType = 'V',
                    Visibility = 'AllUsers',
                    LinkedEntityId = quoteId
                );
            }

            // Step 4: Create public distribution
            ContentDistribution cd = new ContentDistribution(
                Name = quote.name+'_Public Link',
                ContentVersionId = latestCV.Id,
                PreferencesAllowViewInBrowser = true,
                PreferencesLinkLatestVersion = true
            );
            if(Schema.SObjectType.ContentDistribution.isCreateable())
            {
                insert cd;
            }

            cd = [
                SELECT DistributionPublicUrl 
                FROM ContentDistribution 
                WHERE Id = :cd.Id 
                WITH SECURITY_ENFORCED
                LIMIT 1
            ];

            linkWrapper = new QuoteLinkDownloadWrapper(cd.DistributionPublicUrl, quote.Name);
            linkWrapper.quoteName = quote.Name;
            linkWrapper.publicUrl = cd.DistributionPublicUrl;
            responses.add(new QuoteLinkResponse(linkWrapper));

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }

        return responses;
    }
}