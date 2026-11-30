<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="za.ac.tut.web.WasteAnalysisResult"%>
<%!
    private String safe(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
%>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");

    if (userId == null || userName == null) {
        response.sendRedirect("login.html");
        return;
    }

    String firstName = userName;
    if (userName != null && userName.contains(" ")) {
        firstName = userName.substring(0, userName.indexOf(" "));
    }

    WasteAnalysisResult latestScan = (WasteAnalysisResult) session.getAttribute("latestScanResult");
    List<WasteAnalysisResult> scannedItems = (List<WasteAnalysisResult>) session.getAttribute("scannedItems");
    int scannedCount = scannedItems == null ? 0 : scannedItems.size();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recycle Ekhaya - Scan Item</title>
    <link rel="stylesheet" href="styling/Schedule_pickup.css">
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Scan Item</h1>
            <p>Hi, <%= safe(firstName) %>. Scan each item, sort it into the right bin, then submit one pickup request when you are done.</p>
            <p><a href="household_user_dashboard.jsp">&lt;- Back to Dashboard</a> | <a href="schedule_pickup.jsp">Go to Pickup Request</a></p>
        </div>

        <% if (request.getAttribute("scanError") != null) { %>
            <div class="scan-alert scan-alert-error"><%= safe(String.valueOf(request.getAttribute("scanError"))) %></div>
        <% } %>

        <% if (latestScan != null && !latestScan.isError()) { %>
            <div class="scan-result-card">
                <span class="scan-label">Latest scan result</span>
                <h2><%= safe(latestScan.getItemName()) %></h2>
                <div class="scan-result-grid">
                    <div>
                        <span>Material</span>
                        <strong><%= safe(latestScan.getMaterialType()) %></strong>
                    </div>
                    <div>
                        <span>Category</span>
                        <strong><%= safe(latestScan.getCategoryLabel()) %></strong>
                    </div>
                    <div>
                        <span>Put it in</span>
                        <strong><%= safe(latestScan.getBinLabel()) %></strong>
                    </div>
                </div>

                <div class="scan-instructions">
                    <h3>How to dispose of it</h3>
                    <ol>
                        <% for (String instruction : latestScan.getDisposalInstructions()) { %>
                            <li><%= safe(instruction) %></li>
                        <% } %>
                    </ol>
                </div>

                <p class="scan-impact"><%= safe(latestScan.getEnvironmentalImpact()) %></p>

                <div class="scan-actions">
                    <a href="#scanForm" class="submit-btn scan-action-secondary">Add Another Item</a>
                    <a href="schedule_pickup.jsp" class="submit-btn">Submit Pickup Request</a>
                </div>
            </div>
        <% } %>

        <% if (scannedCount > 0) { %>
            <div class="scanned-list">
                <span class="scan-label">Items added to this pickup</span>
                <% for (int i = 0; i < scannedItems.size(); i++) {
                    WasteAnalysisResult item = scannedItems.get(i);
                %>
                    <div class="scanned-list-row">
                        <strong><%= i + 1 %>. <%= safe(item.getItemName()) %></strong>
                        <span><%= safe(item.getPickupMaterial()) %> | <%= safe(item.getBinLabel()) %></span>
                    </div>
                <% } %>
            </div>
        <% } %>

        <form id="scanForm" action="WasteScanServlet.do" method="POST" enctype="multipart/form-data">
            <label class="upload-zone" id="uploadZone" for="fileInput">
                <span class="upload-icon">+</span>
                <strong>Choose or drop another item photo</strong>
                <span>JPEG or PNG, up to 5 MB</span>
                <input type="file" id="fileInput" name="wasteImage" accept="image/*" required>
            </label>

            <div id="previewContainer" class="preview-container" style="display:none;">
                <img id="previewImage" src="#" alt="Selected item preview">
                <p id="selectedName"></p>
            </div>

            <button type="submit" id="scanButton" class="submit-btn" disabled>Scan Item</button>
        </form>
    </div>

    <div class="scanner-overlay" id="scannerOverlay">
        <div class="scanner-loader"></div>
        <p>Analysing your item...</p>
    </div>

    <script>
        const fileInput = document.getElementById('fileInput');
        const uploadZone = document.getElementById('uploadZone');
        const previewContainer = document.getElementById('previewContainer');
        const previewImage = document.getElementById('previewImage');
        const selectedName = document.getElementById('selectedName');
        const scanButton = document.getElementById('scanButton');
        const scanForm = document.getElementById('scanForm');
        const scannerOverlay = document.getElementById('scannerOverlay');

        function useFile(file) {
            if (!file || !file.type.startsWith('image/')) {
                alert('Please select an image file.');
                return;
            }
            if (file.size > 5 * 1024 * 1024) {
                alert('Image is too large. Please choose a file under 5 MB.');
                return;
            }
            const reader = new FileReader();
            reader.onload = function(e) {
                previewImage.src = e.target.result;
                previewContainer.style.display = 'block';
            };
            reader.readAsDataURL(file);
            selectedName.textContent = file.name;
            scanButton.disabled = false;
        }

        fileInput.addEventListener('change', function() {
            if (fileInput.files.length > 0) {
                useFile(fileInput.files[0]);
            }
        });

        uploadZone.addEventListener('dragover', function(e) {
            e.preventDefault();
            uploadZone.classList.add('drag-over');
        });

        uploadZone.addEventListener('dragleave', function() {
            uploadZone.classList.remove('drag-over');
        });

        uploadZone.addEventListener('drop', function(e) {
            e.preventDefault();
            uploadZone.classList.remove('drag-over');
            const file = e.dataTransfer.files[0];
            const dataTransfer = new DataTransfer();
            dataTransfer.items.add(file);
            fileInput.files = dataTransfer.files;
            useFile(file);
        });

        scanForm.addEventListener('submit', function() {
            scannerOverlay.classList.add('active');
        });
    </script>
</body>
</html>
