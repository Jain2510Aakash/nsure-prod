@isTest
public class SyncControllerTest {
    public static List<String> capturedEndpoints = new List<String>();
    public static List<String> capturedBodies = new List<String>();
    private class MockSyncControllerJsonBuilder {
        public  String generatePolicyJson(Date fromDate, Date toDate, Integer rowsPerPage) {
            return '{"from":"' + fromDate + '","to":"' + toDate + '","rows":' + rowsPerPage + '}';
        }
    }
    
    public class MockSyncPolicyQueue implements Queueable {
       
        
        String endpoint;
        String body;
        
        public MockSyncPolicyQueue(String ep, String json) {
            this.endpoint = ep;
            this.body = json;
        }
        
        public void execute(QueueableContext qc) {
            capturedEndpoints.add(endpoint);
            capturedBodies.add(body);
        }
    }
    
    @isTest
    static void testSplitInto30DayIntervals() {
        
        DateTime startDt = DateTime.newInstance(2025, 01, 01, 0, 0, 0);
        DateTime endDt   = DateTime.newInstance(2025, 02, 15, 0, 0, 0); // 46 days range
        
        Test.startTest();
        List<Map<String, Date>> intervals = SyncController.splitInto30DayIntervals(startDt, endDt);
        Test.stopTest();
        
    }
    
    @isTest
    static void testSyncRecords() {
        
        Test.startTest();
        
        DateTime startDt = DateTime.newInstance(2025,01,01,0,0,0);
        DateTime endDt   = DateTime.newInstance(2025,01,20,0,0,0); // 20 days → only 1 interval
        
        SyncController.syncRecords(startDt, endDt, 'Policy');
        
        Test.stopTest();
        
    }
}