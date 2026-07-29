<%@ page language="java" contentType="text/html; charset=UTF-8" %>

<!-- ===== CareSuite ECG Loader ===== -->
<style>
/* Blurred background loader */
#pageLoader.blur-background {
    position: fixed;
    inset: 0;
    background: rgba(255, 255, 255, 0.95);
    backdrop-filter: blur(10px);
    -webkit-backdrop-filter: blur(10px);
    z-index: 9999;
    display: flex;
    justify-content: center;
    align-items: center;
    flex-direction: column;
}

/* ECG container */
.ecg-container {
    text-align: center;
    position: relative;
    width: 100%;
    max-width: 600px;
    padding: 40px 20px;
}

/* ECG line container */
.ecg-line-container {
    position: relative;
    width: 100%;
    height: 150px;
    overflow: hidden;
    margin-bottom: 30px;
}

/* Blurry background ECG lines */
.ecg-bg-line {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    opacity: 0.3;
    filter: blur(3px);
}

.ecg-bg-line::before {
    content: "";
    position: absolute;
    top: 50%;
    left: 0;
    width: 100%;
    height: 2px;
    background: linear-gradient(
        90deg,
        transparent 0%,
        #38a169 10%,
        #38a169 20%,
        transparent 30%,
        transparent 40%,
        #38a169 50%,
        #38a169 60%,
        transparent 70%,
        transparent 80%,
        #38a169 90%,
        #38a169 100%
    );
    background-size: 200% 100%;
    animation: moveBgLine 3s linear infinite;
    transform: translateY(-50%);
}

.ecg-bg-line.delay-1::before {
    animation-delay: 0.5s;
    opacity: 0.2;
}

.ecg-bg-line.delay-2::before {
    animation-delay: 1s;
    opacity: 0.1;
}

@keyframes moveBgLine {
    0% {
        background-position: 200% 0;
    }
    100% {
        background-position: -200% 0;
    }
}

/* Main ECG line */
.ecg-main-line {
    position: relative;
    z-index: 2;
    width: 100%;
    height: 100%;
    filter: drop-shadow(0 2px 4px rgba(56, 161, 105, 0.3));
}

.ecg-main-line polyline {
    stroke-dasharray: 1500;
    stroke-dashoffset: 1500;
    animation: drawLine 2s ease-in-out infinite;
}

@keyframes drawLine {
    0% {
        stroke-dashoffset: 1500;
        opacity: 0.5;
    }
    50% {
        opacity: 1;
    }
    100% {
        stroke-dashoffset: 0;
        opacity: 0.5;
    }
}

/* Typing text */
.simple-text {
    font-family: 'Arial', sans-serif;
    font-size: 24px;
    font-weight: 600;
    color: #2d3748;
    letter-spacing: 2px;
    height: 32px;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-top: 20px;
}

.typed-text {
    color: #38a169;
}

.blinking-cursor {
    color: #e53e3e;
    animation: blink 1s infinite;
    margin-left: 2px;
    font-weight: 300;
}

@keyframes blink {
    0%, 50% { opacity: 1; }
    51%, 100% { opacity: 0; }
}

/* Subtle pulse animation */
@keyframes subtlePulse {
    0%, 100% { 
        transform: scale(1);
        opacity: 0.95;
    }
    50% { 
        transform: scale(1.01);
        opacity: 1;
    }
}

#pageLoader.blur-background {
    animation: subtlePulse 3s ease-in-out infinite;
}

/* Responsive */
@media (max-width: 768px) {
    .ecg-line-container {
        height: 120px;
    }
    
    .simple-text {
        font-size: 20px;
    }
    
    #pageLoader.blur-background {
        backdrop-filter: blur(5px);
        -webkit-backdrop-filter: blur(5px);
    }
}
</style>

<div id="pageLoader" class="blur-background">
    <div class="ecg-container">
        <div class="ecg-line-container">
            <div class="ecg-bg-line"></div>
            <div class="ecg-bg-line delay-1"></div>
            <div class="ecg-bg-line delay-2"></div>

            <svg viewBox="0 0 500 100" class="ecg-main-line">
                <polyline
                    points="0,50 40,50 55,20 70,80 85,50 120,50 150,50 170,25 190,75 210,50 260,50 280,70 300,30 320,70 340,50 380,50 400,20 420,80 440,50 500,50"
                    fill="none"
                    stroke="#38a169"
                    stroke-width="4"
                    stroke-linecap="round" />
            </svg>
        </div>

        <div class="simple-text">
            <span class="typed-text"></span>
            <span class="blinking-cursor">|</span>
        </div>
    </div>
</div>

<script>
window.addEventListener("load", function() {
    const loader = document.getElementById("pageLoader");
    const typedText = document.querySelector('.typed-text');
    const text = "CareSuite❤️";
    let charIndex = 0;

    function typeWriter() {
        if (charIndex < text.length) {
            typedText.textContent += text.charAt(charIndex);
            charIndex++;
            setTimeout(typeWriter, charIndex === 1 ? 300 : 150);
        }
    }

    setTimeout(typeWriter, 800);

    setTimeout(function() {
        loader.style.transition = 'all 0.5s ease';
        loader.style.opacity = '0';
        loader.style.transform = 'translateY(-20px)';

        setTimeout(() => loader.remove(), 500);
    }, 3000);
});
</script>
<!-- ===== End ECG Loader ===== -->
