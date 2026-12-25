package com.nguyenvudev.domain.repository;

import com.nguyenvudev.domain.model.entity.TicketOrder;

public interface OrderDeductionRepository {
    int insertOrder(String nTable, TicketOrder ticketOrder);
}
