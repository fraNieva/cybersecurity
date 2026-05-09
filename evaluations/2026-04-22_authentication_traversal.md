# Security Assessment - April 22, 2026

**Topic:** Server-side Vulnerabilities (Access Control, Authentication, Path Traversal)
**Score:** 9/10

---

## Questions & Answers

### Question 1: Vertical vs. Horizontal Privilege Escalation
**Answer:** Vertical Privilege Escalation is when a hacker enters the app or the system with an user with some privileges and then can use admin or another user with more privileges and roles. And horizontal is when the hacker can use another user data but at the same level. In the horizontal, the hacker won't win more privileges or accesses but can see data that is not related to the user logged.
**Result:** Correct.

### Question 2: IDOR to Vertical Escalation
**Answer:** when changing an id, for instance an user id, if the target user is an admin, then the hacker would get admin credentials or access in order to modify anything (vertical escalation)
**Result:** Correct.

### Question 3: Username Enumeration
**Answer:** when trying usernames and passwords, if the username is correct, the website might show a message that only the password is incorrect, so the hacker can know now that this username is correct. Also you can try in a registration form trying usernames and when it says that the username is used, the hacker knows an username.
**Result:** Correct.

### Question 4: Log Poisoning Process
**Answer:** to perform log poisoning, the attacker can access to the system logs (/var/log/appache2/access.log), then he sends a request containing an script in the payload that is written in the logs. With Path Traversal, the attacker includes the log file forcing the server to execute the injected code.
**Result:** Correct.

### Question 5: Stripping Defense Bypass & Allow-listing
**Answer:** *[User requested explanation]*
**Explanation Provided:**
1. **Bypass:** Use nested sequences like `....//` which results in `../` after a single-pass filter. Also URL encoding.
2. **Logic:** Blacklisting is reactive and easy to miss variations. Allow-listing is proactive and "fails closed," rejecting anything not explicitly permitted.
**Result:** Learned.

---

## Feedback
*   **Strengths:** Excellent grasp of high-level concepts and attack flows (especially Log Poisoning). Technical accuracy in descriptions.
*   **Improvements:** Focus on deep-dive input validation strategies. Move from "filtering bad input" to "defining good input" (Allow-listing).
