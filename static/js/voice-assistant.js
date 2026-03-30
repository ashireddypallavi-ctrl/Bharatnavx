// ════════════════════════════════════════════════════════════
// BharatNavX Voice Assistant
// Handles speech recognition and voice-based Q&A
// ════════════════════════════════════════════════════════════

class BharatNavXVoiceAssistant {
  constructor() {
    this.recognition = null;
    this.isListening = false;
    this.isSpeaking = false;
    this.initSpeechRecognition();
  }

  initSpeechRecognition() {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (!SpeechRecognition) {
      console.warn('Speech Recognition not supported in this browser');
      return;
    }
    
    this.recognition = new SpeechRecognition();
    this.recognition.continuous = false;
    this.recognition.interimResults = true;
    this.recognition.language = 'en-IN';

    this.recognition.onstart = () => {
      this.isListening = true;
      this.updateMicButton(true);
      this.showVoiceStatus('🎤 Listening...');
    };

    this.recognition.onresult = (event) => {
      let interimTranscript = '';
      for (let i = event.resultIndex; i < event.results.length; i++) {
        const transcript = event.results[i][0].transcript;
        if (event.results[i].isFinal) {
          this.handleUserQuestion(transcript);
        } else {
          interimTranscript += transcript;
        }
      }
      if (interimTranscript) {
        this.showVoiceStatus(`🎤 Heard: "${interimTranscript}"`);
      }
    };

    this.recognition.onerror = (event) => {
      console.error('Voice error:', event.error);
      
      // Handle different error types with helpful instructions
      let errorMsg = '❌ Error: ';
      switch(event.error) {
        case 'not-allowed':
          errorMsg = '🔒 <b>Microphone Access Denied</b><br>' +
                    '👉 <b>Quick Fix:</b><br>' +
                    '<b>Chrome/Edge:</b> 1️⃣ Click the lock/info icon left of URL 2️⃣ Select "Allow" for Microphone 3️⃣ Refresh page<br>' +
                    '<b>Firefox:</b> 1️⃣ Click the shield icon 2️⃣ Allow microphone access<br>' +
                    '<b>Safari:</b> Settings → Privacy → Microphone → Allow<br><br>' +
                    '💡 <i>Tip: Try voice search again after enabling permission</i>';
          break;
        case 'network':
          errorMsg = '📡 <b>Network Error</b><br>' +
                    'Please check your internet connection and try again.';
          break;
        case 'no-speech':
          errorMsg = '🤐 <b>No Speech Detected</b><br>' +
                    'Please speak clearly and try again. Make sure your microphone is working.';
          break;
        case 'not-supported':
          errorMsg = '❌ <b>Voice Not Supported</b><br>' +
                    'Your browser does not support voice recognition.<br>' +
                    'Please use Chrome, Edge, or Firefox.';
          break;
        default:
          errorMsg += event.error;
      }
      
      this.showVoiceStatus(errorMsg);
      this.isListening = false;
      this.updateMicButton(false);
    };

    this.recognition.onend = () => {
      this.isListening = false;
      this.updateMicButton(false);
    };
  }

  startListening() {
    if (!this.recognition) {
      alert('Voice recognition not supported in your browser. Please use Chrome, Edge, or Firefox.');
      return;
    }
    if (!this.isListening) {
      // Try to request microphone permission first
      navigator.mediaDevices.getUserMedia({ audio: true })
        .then(stream => {
          // Permission granted, stop the stream and start recognition
          stream.getTracks().forEach(track => track.stop());
          try {
            this.recognition.start();
          } catch (e) {
            console.log('Recognition error:', e);
          }
        })
        .catch(err => {
          // Permission denied - show helpful message
          let msg = '🔒 <b>Microphone Access Denied</b><br><b>Fix:</b><br><b>Chrome/Edge:</b> 1️⃣ Click lock icon 2️⃣ Select Allow 3️⃣ Refresh<br><b>Firefox:</b> 1️⃣ Shield icon 2️⃣ Allow<br><b>Safari:</b> Settings → Privacy → Microphone → Allow';
          this.showVoiceStatus(msg);
          this.isListening = false;
          this.updateMicButton(false);
        });
    }
  }

  stopListening() {
    if (this.isListening) {
      this.recognition.stop();
    }
  }

  async handleUserQuestion(question) {
    this.showVoiceStatus(`📝 Processing: "${question}"`);
    
    try {
      const response = await fetch('/api/voice-query', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ question: question })
      });

      if (!response.ok) throw new Error('API Error');
      
      const data = await response.json();
      const answer = data.answer || 'Sorry, I could not find an answer to that question.';
      
      this.showVoiceStatus(`🤖 Response: ${answer}`);
      this.speak(answer);
    } catch (error) {
      const errorMsg = 'Sorry, I encountered an error. Please try again.';
      this.showVoiceStatus(`❌ ${errorMsg}`);
      this.speak(errorMsg);
    }
  }

  speak(text) {
    if (!('speechSynthesis' in window)) {
      console.warn('Text-to-speech not supported');
      return;
    }

    // Cancel any ongoing speech
    window.speechSynthesis.cancel();

    const utterance = new SpeechSynthesisUtterance(text);
    utterance.rate = 0.95;
    utterance.pitch = 1;
    utterance.volume = 1;
    utterance.lang = 'en-IN';

    utterance.onstart = () => {
      this.isSpeaking = true;
      this.showVoiceStatus('🔊 Speaking...');
    };

    utterance.onend = () => {
      this.isSpeaking = false;
      this.showVoiceStatus('✨ Ready. Click 🎤 or say "Hey BharatNavX"');
    };

    utterance.onerror = () => {
      this.isSpeaking = false;
    };

    window.speechSynthesis.speak(utterance);
  }

  updateMicButton(listening) {
    const btn = document.getElementById('voiceMicBtn');
    if (btn) {
      btn.style.background = listening ? 'linear-gradient(135deg, #ef4444, #c53030)' : 'linear-gradient(135deg, #1565C0, #0D3B6E)';
      btn.style.boxShadow = listening ? '0 0 20px rgba(239, 68, 68, 0.5)' : '0 4px 16px rgba(21, 101, 192, 0.35)';
      btn.textContent = listening ? '🎙️ Stop' : '🎤 Listen';
    }
  }

  showVoiceStatus(message) {
    const status = document.getElementById('voiceStatus');
    if (status) {
      status.textContent = message;
      status.style.opacity = '1';
      setTimeout(() => {
        if (!this.isListening && !this.isSpeaking) {
          status.style.opacity = '0.6';
        }
      }, 3000);
    }
  }
}

// Initialize voice assistant
let voiceAssistant = null;

document.addEventListener('DOMContentLoaded', () => {
  voiceAssistant = new BharatNavXVoiceAssistant();
});

function toggleVoice() {
  if (!voiceAssistant) return;
  
  if (voiceAssistant.isListening) {
    voiceAssistant.stopListening();
  } else {
    voiceAssistant.startListening();
  }
}
