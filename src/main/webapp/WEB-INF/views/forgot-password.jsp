<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<div class="auth">
  <div class="card">
    <h2>Reset Password</h2>
    <p class="muted">Enter your registered email and a new password</p>
    <%@ include file="fragments/flash.jspf" %>
    <form method="post" action="${ctx}/forgot-password">
      <input type="hidden" name="_csrf" value="${csrf}">
      <label>Registered Email
        <input type="email" name="email" required autofocus>
      </label>
      <label>New Password
        <input type="password" name="password" required>
      </label>
      <label>Confirm New Password
        <input type="password" name="confirm" required>
      </label>
      <button class="btn" type="submit">Update password</button>
    </form>
    <p class="muted"><a href="${ctx}/login">Back to sign in</a></p>
  </div>
</div>
</body></html>