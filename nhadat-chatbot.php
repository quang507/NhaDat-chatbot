<?php
/*
Plugin Name: NhaDat Chatbot
Plugin URI: https://nhadat.company
Description: Tích hợp AI Chatbot dạng Popup ẩn hiện
Version: 1.2.0
Author: NhaDat Team
*/

if (!defined('ABSPATH')) { exit; }

add_action('wp_footer', function() { 
    $chatbot_url = 'https://nha-dat-chatbot.vercel.app/embed';
    ?>
    <style>
        #nhadat-ai-widget {
            position: fixed;
            bottom: 20px;
            right: 20px; /* Có thể đổi thành left: 20px nếu muốn nằm bên trái */
            z-index: 999999;
            display: flex;
            flex-direction: column;
            align-items: flex-end;
        }
        #nhadat-ai-iframe-container {
            display: none;
            position: relative;
            width: 320px;
            height: min(480px, calc(100vh - 110px));
            border-radius: 12px;
            box-shadow: 0 5px 25px rgba(0,0,0,0.2);
            /* clip (KHÔNG phải hidden): khung overflow:hidden vẫn là khung CUỘN ĐƯỢC.
               Iframe bên trong cao 117,65% (rồi scale 0.85 cho vừa) nên thừa ~85px;
               mỗi lần khách gõ vào ô nhập, trình duyệt tự cuộn khung để "đưa ô nhập
               vào tầm nhìn" -> cả đoạn chat bị nhích lên, mất header, hở trắng bên dưới.
               overflow:clip không tạo khung cuộn nên không còn gì để cuộn. */
            overflow: hidden;
            overflow: clip;
            margin-bottom: 12px;
            background: #fff;
            border: 1px solid #ddd;
            transition: all 0.3s ease;
        }
        /* Hiển thị khung chat khi có class active */
        #nhadat-ai-iframe-container.active {
            display: block;
        }
        /* Thu nhỏ nội dung chat còn 85% cho vừa khung 320px. position:absolute +
           top/left 0 để iframe luôn neo góc trên-trái của khung. */
        #nhadat-ai-iframe-container iframe {
            position: absolute;
            top: 0;
            left: 0;
            width: 117.65%;
            height: 117.65%;
            max-width: none;
            border: none;
            transform: scale(0.85);
            transform-origin: 0 0;
        }
        #nhadat-ai-button {
            width: 52px;
            height: 52px;
            background-color: #d13023; /* Màu đỏ đô, mày có thể đổi mã màu tùy ý */
            border-radius: 50%;
            cursor: pointer;
            box-shadow: 0 4px 10px rgba(0,0,0,0.3);
            display: flex;
            justify-content: center;
            align-items: center;
            transition: transform 0.2s;
        }
        #nhadat-ai-button:hover {
            transform: scale(1.05);
        }
        #nhadat-ai-button svg {
            width: 26px;
            height: 26px;
            fill: #fff;
        }
        
        /* Chỉnh lại kích thước cho mobile */
        @media (max-width: 480px) {
            #nhadat-ai-iframe-container {
                width: 90vw;
                height: 70vh;
                right: 5vw;
            }
            #nhadat-ai-iframe-container iframe {
                width: 100%;
                height: 100%;
                transform: none;
            }
        }
    </style>

    <div id="nhadat-ai-widget">
        <div id="nhadat-ai-iframe-container">
            <iframe src="<?php echo esc_url($chatbot_url); ?>" allow="microphone;camera;"></iframe>
        </div>
        <div id="nhadat-ai-button" onclick="toggleNhaDatChat()">
            <!-- Icon Chat SVG -->
            <svg viewBox="0 0 24 24"><path d="M20 2H4c-1.1 0-2 .9-2 2v18l4-4h14c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2z"></path></svg>
        </div>
    </div>

    <script>
        function toggleNhaDatChat() {
            var container = document.getElementById('nhadat-ai-iframe-container');
            container.classList.toggle('active');
            container.scrollTop = 0;
        }
        // Dự phòng cho trình duyệt cũ chưa có overflow:clip (Safari < 16): hễ khung bị
        // cuộn (do trình duyệt tự đưa ô nhập vào tầm nhìn) thì trả ngay về vị trí 0.
        (function () {
            var c = document.getElementById('nhadat-ai-iframe-container');
            if (!c) return;
            c.addEventListener('scroll', function () {
                if (c.scrollTop !== 0) c.scrollTop = 0;
                if (c.scrollLeft !== 0) c.scrollLeft = 0;
            });
        })();
    </script>
    <?php
});
