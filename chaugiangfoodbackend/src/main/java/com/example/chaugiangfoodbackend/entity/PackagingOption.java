package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** Một cách đóng thùng: số lon/chai mỗi thùng, số thùng mỗi container (nếu đã có số liệu). */
@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class PackagingOption {
    @Column(name = "units_per_carton", nullable = false)
    private Integer unitsPerCarton;

    @Column(name = "cartons_per_container")
    private Integer cartonsPerContainer;
}
