package com.nguyenvudev.domain.service;

import com.nguyenvudev.domain.model.entity.TicketOrder;

public interface OrderDeductionDomainService {
    void insertOrder(TicketOrder ticketOrder,String nTable);
}
