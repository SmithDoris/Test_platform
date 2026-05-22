package com.testflow.performance.service;

import com.testflow.performance.entity.PerformanceTest;
import com.testflow.performance.entity.TestReport;

import java.util.Map;

public interface PerformanceExecuteService {

    TestReport executePerformanceTest(Long testId);

    TestReport executeWithJMeterLike(Long testId, int threads, int durationSeconds, int rampUpSeconds, String targetUrl, String method, String body);

    Map<String, Object> getRunningStatus(Long testId);

    void stopTest(Long testId);

    class PressureResult {
        private int totalRequests;
        private int successCount;
        private int failCount;
        private double avgResponseTime;
        private double maxResponseTime;
        private double minResponseTime;
        private double tps;
        private double p50ResponseTime;
        private double p90ResponseTime;
        private double p99ResponseTime;
        private Map<Integer, Long> statusCodeDistribution;

        public int getTotalRequests() { return totalRequests; }
        public void setTotalRequests(int totalRequests) { this.totalRequests = totalRequests; }
        public int getSuccessCount() { return successCount; }
        public void setSuccessCount(int successCount) { this.successCount = successCount; }
        public int getFailCount() { return failCount; }
        public void setFailCount(int failCount) { this.failCount = failCount; }
        public double getAvgResponseTime() { return avgResponseTime; }
        public void setAvgResponseTime(double avgResponseTime) { this.avgResponseTime = avgResponseTime; }
        public double getMaxResponseTime() { return maxResponseTime; }
        public void setMaxResponseTime(double maxResponseTime) { this.maxResponseTime = maxResponseTime; }
        public double getMinResponseTime() { return minResponseTime; }
        public void setMinResponseTime(double minResponseTime) { this.minResponseTime = minResponseTime; }
        public double getTps() { return tps; }
        public void setTps(double tps) { this.tps = tps; }
        public double getP50ResponseTime() { return p50ResponseTime; }
        public void setP50ResponseTime(double p50ResponseTime) { this.p50ResponseTime = p50ResponseTime; }
        public double getP90ResponseTime() { return p90ResponseTime; }
        public void setP90ResponseTime(double p90ResponseTime) { this.p90ResponseTime = p90ResponseTime; }
        public double getP99ResponseTime() { return p99ResponseTime; }
        public void setP99ResponseTime(double p99ResponseTime) { this.p99ResponseTime = p99ResponseTime; }
        public Map<Integer, Long> getStatusCodeDistribution() { return statusCodeDistribution; }
        public void setStatusCodeDistribution(Map<Integer, Long> statusCodeDistribution) { this.statusCodeDistribution = statusCodeDistribution; }
    }
}
