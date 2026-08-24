async function startWebcam() {
    const video = document.getElementById('video');
    if (video) {
        try {
            const stream = await navigator.mediaDevices.getUserMedia({
                video: { width: { ideal: 640 }, height: { ideal: 480 } }
            });
            video.srcObject = stream;
            await new Promise(resolve => {
                video.onloadedmetadata = () => {
                    video.play();
                    resolve();
                };
            });
        } catch (err) {
            showAlert('Could not access webcam. Please allow camera access.', 'error');
        }
    }
}

function dataURLtoBlob(dataURL) {
    const arr = dataURL.split(',');
    const mime = arr[0].match(/:(.*?);/)[1];
    const bstr = atob(arr[1]);
    let n = bstr.length;
    const u8arr = new Uint8Array(n);
    while (n--) u8arr[n] = bstr.charCodeAt(n);
    return new Blob([u8arr], { type: mime });
}

function showAlert(msg, type) {
    const alertDiv = document.getElementById('alertMsg');
    if (alertDiv) {
        alertDiv.innerHTML = `<div class="alert alert-${type}">${msg}</div>`;
        setTimeout(() => alertDiv.innerHTML = '', 3000);
    }
}

function showLoader() {
    const loader = document.getElementById('loader');
    if (loader) loader.style.display = 'block';
}

function hideLoader() {
    const loader = document.getElementById('loader');
    if (loader) loader.style.display = 'none';
}

