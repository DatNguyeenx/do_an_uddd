<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 340" width="100%" height="100%">
  <defs>
    <!-- Bầu trời bình minh nhiệt đới -->
    <linearGradient id="skyGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#064E3B" />
      <stop offset="45%" stop-color="#0D9488" />
      <stop offset="85%" stop-color="#14B8A6" />
      <stop offset="100%" stop-color="#F59E0B" stop-opacity="0.85" />
    </linearGradient>

    <!-- Ánh mặt trời ấm áp -->
    <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#FEF3C7" stop-opacity="1" />
      <stop offset="45%" stop-color="#FBBF24" stop-opacity="0.7" />
      <stop offset="100%" stop-color="#F59E0B" stop-opacity="0" />
    </radialGradient>

    <!-- Dãy núi trùng điệp -->
    <linearGradient id="mountainFar" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#115E59" stop-opacity="0.75" />
      <stop offset="100%" stop-color="#042F2E" stop-opacity="0.9" />
    </linearGradient>

    <linearGradient id="mountainNear" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#0F766E" />
      <stop offset="100%" stop-color="#022C22" />
    </linearGradient>

    <!-- Mặt nước vịnh xanh ngọc -->
    <linearGradient id="waterGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#0D9488" />
      <stop offset="50%" stop-color="#0F766E" />
      <stop offset="100%" stop-color="#042F2E" />
    </linearGradient>

    <clipPath id="roundedBanner">
      <rect x="0" y="0" width="1200" height="340" rx="20" ry="20" />
    </clipPath>
  </defs>

  <g clip-path="url(#roundedBanner)">
    <!-- Nền trời -->
    <rect width="1200" height="340" fill="url(#skyGrad)" />

    <!-- Hào quang mặt trời chuyển động nhẹ -->
    <circle cx="930" cy="115" r="135" fill="url(#sunGlow)">
      <animate attributeName="r" values="125;148;125" dur="6s" repeatCount="indefinite" />
      <animate attributeName="opacity" values="0.85;1;0.85" dur="6s" repeatCount="indefinite" />
    </circle>
    <circle cx="930" cy="115" r="46" fill="#FEF08A" opacity="0.95" />

    <!-- Đám mây trôi 1 -->
    <g opacity="0.22" fill="#FFFFFF">
      <path d="M120,75 Q145,50 175,70 Q205,45 235,72 Q260,72 260,90 L110,90 Q105,75 120,75 Z">
        <animateTransform attributeName="transform" type="translate" from="-80 0" to="1250 0" dur="38s" repeatCount="indefinite" />
      </path>
    </g>

    <!-- Đám mây trôi 2 -->
    <g opacity="0.16" fill="#FEF3C7">
      <path d="M520,52 Q545,32 575,48 Q600,28 628,50 Q650,52 648,66 L510,66 Q505,52 520,52 Z">
        <animateTransform attributeName="transform" type="translate" from="-200 0" to="1100 0" dur="46s" repeatCount="indefinite" />
      </path>
    </g>

    <!-- Đàn chim bay ngang trời -->
    <g stroke="#FEF3C7" stroke-width="2" fill="none" stroke-linecap="round" opacity="0.8">
      <path d="M760,88 Q768,80 776,88 Q784,80 792,88">
        <animateTransform attributeName="transform" type="translate" values="0,0; 35,-12; 70,0" dur="8s" repeatCount="indefinite" />
      </path>
      <path d="M805,72 Q811,66 817,72 Q823,66 829,72">
        <animateTransform attributeName="transform" type="translate" values="0,0; 30,-10; 60,0" dur="8s" repeatCount="indefinite" />
      </path>
      <path d="M785,104 Q790,99 795,104 Q800,99 805,104">
        <animateTransform attributeName="transform" type="translate" values="0,0; 32,-8; 64,0" dur="8s" repeatCount="indefinite" />
      </path>
    </g>

    <!-- Lớp núi đá vôi xa (Hạ Long / Ninh Bình) -->
    <path d="M0,235 L65,175 L125,210 L195,145 L265,205 L340,160 L415,215 L495,155 L575,208 L650,170 L725,212 L810,148 L885,195 L965,138 L1045,198 L1130,162 L1200,205 L1200,250 L0,250 Z" fill="url(#mountainFar)" />

    <!-- Hòn đảo đá vôi đặc trưng bên phải -->
    <path d="M835,245 C842,190 860,162 885,165 C905,168 912,195 928,185 C945,175 962,198 972,245 Z" fill="url(#mountainNear)" />
    <path d="M1015,245 C1025,182 1048,150 1072,155 C1095,160 1108,195 1122,245 Z" fill="url(#mountainNear)" />

    <!-- Thuyền buồm truyền thống lướt nhẹ -->
    <g>
      <animateTransform attributeName="transform" type="translate" values="0,0; 28,0; 0,0" dur="10s" repeatCount="indefinite" />
      <!-- Thân thuyền -->
      <path d="M905,242 L945,242 L938,250 L912,250 Z" fill="#78350F" />
      <!-- Cánh buồm -->
      <path d="M925,212 L942,239 L925,239 Z" fill="#FDE68A" />
      <path d="M923,216 L910,239 L923,239 Z" fill="#F59E0B" />
    </g>

    <!-- Mặt nước vịnh -->
    <rect x="0" y="242" width="1200" height="98" fill="url(#waterGrad)" />

    <!-- Sóng nước chuyển động lớp 1 -->
    <path d="M-60,255 Q30,245 120,255 T300,255 T480,255 T660,255 T840,255 T1020,255 T1200,255 T1380,255 L1380,340 L-60,340 Z" fill="#14B8A6" opacity="0.22">
      <animateTransform attributeName="transform" type="translate" values="0,0; -180,0; 0,0" dur="9s" repeatCount="indefinite" />
    </path>

    <!-- Sóng nước chuyển động lớp 2 -->
    <path d="M-120,278 Q-20,268 80,278 T280,278 T480,278 T680,278 T880,278 T1080,278 T1280,278 L1280,340 L-120,340 Z" fill="#042F2E" opacity="0.35">
      <animateTransform attributeName="transform" type="translate" values="-120,0; 60,0; -120,0" dur="11s" repeatCount="indefinite" />
    </path>

    <!-- Phản chiếu ánh mặt trời lấp lánh trên mặt nước -->
    <g fill="#FDE68A" opacity="0.55">
      <rect x="905" y="256" width="52" height="3" rx="1.5">
        <animate attributeName="width" values="38;64;38" dur="3.5s" repeatCount="indefinite" />
        <animate attributeName="opacity" values="0.3;0.8;0.3" dur="3.5s" repeatCount="indefinite" />
      </rect>
      <rect x="892" y="270" width="76" height="3" rx="1.5">
        <animate attributeName="width" values="82;48;82" dur="4.2s" repeatCount="indefinite" />
        <animate attributeName="opacity" values="0.7;0.25;0.7" dur="4.2s" repeatCount="indefinite" />
      </rect>
      <rect x="912" y="285" width="40" height="2.5" rx="1.2">
        <animate attributeName="width" values="28;55;28" dur="3s" repeatCount="indefinite" />
      </rect>
    </g>

    <!-- Khung nội dung chữ bên trái -->
    <g transform="translate(64, 78)">
      <!-- Badge nhỏ -->
      <rect x="0" y="0" width="218" height="28" rx="14" fill="#FFFFFF" fill-opacity="0.16" />
      <circle cx="16" cy="14" r="5" fill="#FBBF24">
        <animate attributeName="opacity" values="1;0.4;1" dur="2s" repeatCount="indefinite" />
      </circle>
      <text x="30" y="18" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-size="12" font-weight="700" letter-spacing="1.2" fill="#FEF3C7">KHÁM PHÁ VIỆT NAM</text>

      <!-- Tiêu đề chính -->
      <text x="0" y="88" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-size="62" font-weight="900" letter-spacing="1" fill="#FFFFFF">VIỆT ĐI</text>

      <!-- Phụ đề -->
      <text x="2" y="124" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-size="18" font-weight="500" fill="#CCFBF1">Nền tảng cẩm nang du lịch, bản đồ điểm đến &amp; kết nối cộng đồng xê dịch</text>

      <!-- Các thẻ điểm nhấn -->
      <g transform="translate(0, 148)" font-family="Segoe UI, Roboto, Helvetica, Arial, sans-serif" font-size="12" font-weight="700">
        <rect x="0" y="0" width="128" height="30" rx="8" fill="#042F2E" fill-opacity="0.55" stroke="#5EEAD4" stroke-opacity="0.4" />
        <text x="64" y="19" text-anchor="middle" fill="#ECFEFF">🗺️ 63 Tỉnh Thành</text>

        <rect x="140" y="0" width="142" height="30" rx="8" fill="#042F2E" fill-opacity="0.55" stroke="#5EEAD4" stroke-opacity="0.4" />
        <text x="211" y="19" text-anchor="middle" fill="#ECFEFF">📍 Bản Đồ &amp; Check-in</text>

        <rect x="294" y="0" width="146" height="30" rx="8" fill="#042F2E" fill-opacity="0.55" stroke="#FBBF24" stroke-opacity="0.5" />
        <text x="367" y="19" text-anchor="middle" fill="#FEF3C7">🧭 Cộng Đồng Review</text>
      </g>
    </g>
  </g>
</svg>