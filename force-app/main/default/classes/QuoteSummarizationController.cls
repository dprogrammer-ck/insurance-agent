/**
 * @description       : This class is used to generate Quote Summary using Einstein LLM prompt template.
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 22-08-2025
 * @last modified by  : Debmallya Pathak
**/

public with sharing class QuoteSummarizationController {
    public static final String MULTI_AUTO = 'Multi Auto';
    public static final String LEVEL_TERM_LIFE = 'Level Term Life';
    public static final String QUOTE_FORMATTER = 'Quote_Formatter';
    public static final String QUOTE_FORMATTER_LIFE = 'Quote_Formatter_life_Insurance';
    public static final String JSON_IDENTIFIER_REGEX = '(?i)^```json\\s*';
    public static final String SPACE_IDENTIFIER_REGEX = '\\s*```$';
    public static final String EMPTY_STRING = '';
    public static final String INPUT_QUOTE = 'Input:Quote';
    public static final String ID = 'id';
    public static final String PROMPT_BUILDER_PREVIEW = 'PromptBuilderPreview';
    public static final String CURRENCY_KEY = '"currency":';
    public static final String CURRENCY_CODE_KEY = '"currencyCode":';




    /**
     * @description       : this class is used initialize the QuoteId as Request 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class QuoteSummaryRequest {
        @InvocableVariable(required=true)
        public Id quoteId;
    }

    /**
     * @description       : this class is used to wrap the Quote Summary response
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class QuoteSummaryResponse {
        @InvocableVariable
        public QuoteSummaryWrapper quoteSummary;

         /**
        * @description : This constructor is used to initialize the QuoteSummaryResponse with the QuoteSummaryWrapper.
        * @author Debmallya Pathak | 16-07-2025 
        * @param summary QuoteSummaryWrapper
        **/
        public QuoteSummaryResponse(QuoteSummaryWrapper summary) {
            this.quoteSummary = summary;
        }
    }
    /**
    * @description : This class is used to generate the Quote Summary by invoking the Einstein LLM prompt template. 
    * @author Debmallya Pathak | 16-07-2025 
    * @param requests 
    * @return Map<String, Object> 
    **/
    
    @InvocableMethod(label='Generate Quote Summary')
    public static List<QuoteSummaryResponse> generateQuoteSummary(List<QuoteSummaryRequest> requests) {
        return QuoteSummarizationHandler.generateQuoteSummary(requests);
    }
}