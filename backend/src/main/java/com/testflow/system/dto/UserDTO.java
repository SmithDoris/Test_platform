package com.testflow.system.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class UserDTO extends PageRequest {
    private Long id;
    private String username;
    private String nickName;
    private Integer status;
    private String password;
    private String email;
    private String phone;
}
