package com.startline.api.service;

import com.startline.api.entity.User;

/**
 * 用户业务接口。
 */
public interface UserService {

    User findByUsername(String username);
}
