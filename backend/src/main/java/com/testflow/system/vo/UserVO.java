package com.testflow.system.vo;

import lombok.Data;

@Data
public class UserVO {
    private Long id;
    private String username;
    private String nickName;
    private String email;
    private String phone;
    private String avatar;
}
