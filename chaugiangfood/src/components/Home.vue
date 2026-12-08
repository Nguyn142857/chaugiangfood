<script setup lang="ts">
import CGlogo from '../assets/logo.png'
</script>
<style lang="css">
.container {
    display: flex;
    align-items: center;
    position: fixed;
}
</style>
<template>

    <section>
        <header>
            <div class="container">
                <nav>
                    <ul>
                        <li><a><img :src="CGlogo" width="100px" alt=""></a></li>
                        <li>Trang chủ</li>
                        <li>Giới thiệu
                            <ul>
                                <li><a>ádsdas</a>2</li>
                                <li>2</li>
                                <li>2</li>
                            </ul>
                        </li>
                        <li>sản phẩm</li>
                        <li>dịch vụ
                            <ul>
                                <li>2</li>
                                <li>2</li>
                                <li>2</li>
                            </ul>
                        </li>
                        <li>tin tức</li>
                        <li>liên hệ</li>
                        <li>Tuyển dụng</li>
                    </ul>
                </nav>
            </div>
        </header>
    </section>
</template>