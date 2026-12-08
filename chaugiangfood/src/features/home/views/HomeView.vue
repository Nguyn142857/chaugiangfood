<script setup lang="js">
import banner1 from '../../../assets/bac1a5d616ade4ce79ed07ee6bd32870c5c5da16.jpg'
import ImgCol1Rows1 from '../../../assets/1.jpg'
import ImgCol2Rows1 from '../../../assets/2.jpg'
import ImgCol3Rows1 from '../../../assets/3.jpg'
import ImgCol4Rows1 from '../../../assets/4.jpg'
import ImgCol1Rows2 from '../../../assets/5.png'
import ImgCol2Rows2 from '../../../assets/6.jpg'
import ImgCol3Rows2 from '../../../assets/7.jpg'
import ImgCol4Rows2 from '../../../assets/9.jpg'
import bgImage from '../../../assets/social image - square/Artboard 1-100.jpg'
</script>
<template>
    <div class="container px-0">
        <div><img :src="banner1" class=" " width="100%"></div>
        <div container justify-content-center>
            <div collapse navbar-collapse flex-grow-0>
                <h1 class="TVIES fw-light">Tropical Vibes in Every Sip</h1>
            </div>
            <div class="container">
                <!-- row-cols-2 trên mobile, row-cols-lg-4 (4 cột) trên màn hình lớn -->
                <div class="row row-cols-2 row-cols-lg-4 g-3">
                    <!-- Hàng 1 -->
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol1Rows1" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol2Rows1" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol3Rows1" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol4Rows1" width="100%"></div>
                    </div>

                    <!-- Hàng 2 -->
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol1Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol2Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol3Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol4Rows2" width="100%"></div>
                    </div>

                    <!-- Hàng 3 -->
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol1Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol2Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol3Rows2" width="100%"></div>
                    </div>
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol4Rows2" width="100%"></div>
                    </div>
                </div>
            </div>
            <div class="container bg-tropical py-2 my-2 rounded-2">
                <div class="row row-cols-1 row-cols-lg-2 g-3">
                    <div class="col">
                        <div class=" text-center"><img :src="ImgCol1Rows2" width="100%"></div>
                    </div>
                    <div class="col d-flex align-items-center">
                        <div class="about-content px-3 px-lg-4 py-3 text-start">
                            <span class="text-uppercase fw-semibold d-block mb-1"
                                style="color: white; letter-spacing: 1px;">
                                About Us
                            </span>
                            <h2 class="mb-3 CGFprocessingtrade">
                                Chau Giang Food Processing Trade
                            </h2>
                            <p class="fw-light lh-lg mb-0" style="color: white;">
                                Established in 1990, Chau Giang Food Processing Trade Company, with more than 35 years
                                of experience, is currently extending its cutting-edge production line system and
                                fostering its expansion into international markets, while continuously providing the
                                highest level of customer service to meet product quality and demand.
                            </p>
                        </div>
                    </div>
                </div>
            </div>
            <div class="container-fluid BGfrom px-0" :style="{ backgroundImage: `url(${bgImage})` }">
                <form class="SubFrom" style="padding-top: 5em; ">
                    <div class="mb-1 text-start">
                        <label for="Name" class="form-label form-label-sm d-block text-start mb-0">Name</label>
                        <input id="Name" type="text" placeholder="value" class="form-control form-control-sm w-100 input-dim">
                    </div>

                    <div class="mb-1 text-start">
                        <label for="Surname" class="form-label form-label-sm d-block text-start mb-0">Surname</label>
                        <input id="Surname" type="text" placeholder="value" class="form-control form-control-sm w-100 input-dim">
                    </div>

                    <div class="mb-1 text-start">
                        <label for="Email" class="form-label form-label-sm d-block text-start mb-0">Email</label>
                        <input id="Email" type="email" placeholder="value" class="form-control form-control-sm w-100 input-dim">
                    </div>

                    <div class="mb-2 text-start">
                        <label for="Messenger"
                            class="form-label form-label-sm d-block text-start mb-0">Messenger</label>
                        <textarea id="Messenger" rows="2" placeholder="value" class="form-control form-control-sm w-100 input-dim"></textarea>
                    </div>

                    <button type="submit" class="btn btn-success btn-sm w-100 py-1 text-white SMbton">Submit</button>
                </form>
            </div>
        </div>
    </div>
</template>
<style lang="css">
.bg-tropical {
    background-color: #8CC540 !important;
}

.BGfrom {
    width: 100%;
    min-width:auto ;
    height:1080px;
    min-height: 900px;
    display: flex;
    justify-content: center;
    align-items: flex-start;
    /* Không căn giữa chiều dọc, bám theo luồng tự nhiên */
    padding: 0px 0px;
    background-size: cover;
    background-position: center;
    background-repeat: no-repeat;
}

.SubFrom {
    width: 100%;
    max-width: 988px;
    padding: 10px 16px;
    border-radius: 12px;
}
.SMbton{
    padding-top: 10em;
    padding-bottom: 0;
}
/* Tùy chỉnh độ mờ của placeholder nếu muốn */
.form-control::placeholder {
  color: rgba(33, 37, 41, 0.4);
}
.text-start{
    padding-top: 0.4em;
    padding-bottom: 0.3em
}
.CGFprocessingtrade {
    font-size: 1.75rem;
    color: #05733B;
    font-weight: 400;
    letter-spacing: 0.5px;
}

.TVIES {
    font-size: 2.5rem;
    color: #8CC540;
    font-weight: 300;
    /* 100: siêu mỏng, 300: mỏng nhẹ, 400: bình thường, 700: đậm */
    letter-spacing: 0.5px;
}
</style>