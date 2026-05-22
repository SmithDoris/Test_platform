package com.testflow.system.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.PageResult;
import com.testflow.system.entity.SysAuditLog;
import com.testflow.system.mapper.SysAuditLogMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AuditLogService {

    private final SysAuditLogMapper auditLogMapper;

    public void saveLog(SysAuditLog log) {
        auditLogMapper.insert(log);
    }

    public PageResult<SysAuditLog> listLogs(String username, String module, String operation,
                                             LocalDateTime startTime, LocalDateTime endTime,
                                             Integer pageNum, Integer pageSize) {
        Page<SysAuditLog> page = new Page<>(pageNum != null ? pageNum : 1, pageSize != null ? pageSize : 20);
        var wrapper = new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<SysAuditLog>();

        if (username != null && !username.isEmpty()) {
            wrapper.like(SysAuditLog::getUsername, username);
        }
        if (module != null && !module.isEmpty()) {
            wrapper.eq(SysAuditLog::getModule, module);
        }
        if (operation != null && !operation.isEmpty()) {
            wrapper.like(SysAuditLog::getOperation, operation);
        }
        if (startTime != null) {
            wrapper.ge(SysAuditLog::getCreateTime, startTime);
        }
        if (endTime != null) {
            wrapper.le(SysAuditLog::getCreateTime, endTime);
        }

        wrapper.orderByDesc(SysAuditLog::getCreateTime);
        Page<SysAuditLog> result = auditLogMapper.selectPage(page, wrapper);
        PageResult<SysAuditLog> pageResult = new PageResult<>();
        pageResult.setTotal(result.getTotal());
        pageResult.setRows(result.getRecords());
        return pageResult;
    }
}
