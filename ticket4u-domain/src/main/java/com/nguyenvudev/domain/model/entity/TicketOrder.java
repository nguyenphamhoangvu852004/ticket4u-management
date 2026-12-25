package com.nguyenvudev.domain.model.entity;


import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.Accessors;

import java.util.Date;

@Data
@Accessors(chain = true)
@NoArgsConstructor
@AllArgsConstructor
public class TicketOrder {

    private Long id;
    private Long userId;
    private String orderNumber;
    private Long totalAmount;
    private String terminalId;
    private String orderNotes;
    private Date orderDate;
//    private String description;
//    private int stockInitial;
//    private int stockAvailable;
//    private boolean isStockPrepared;
//    private Long priceOriginal;
//    private Long priceFlash;
//    private Date saleStartTime;
//    private Date saleEndTime;
//    private int status;
//    private Long activityId;
    private Date updatedAt;
    private Date createdAt;
}
