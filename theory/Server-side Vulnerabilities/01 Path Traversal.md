# PATH TRAVERSAL
Path traversal is also known as directory traversal. These vulnerabilities enable an attacker to read arbitrary files on the server that is running an application. This might include:
- Application code and data.
- Credentials for back-end systems.
- Sensitive operating system files.

In some cases, an attacker might be able to write arbitrary files on the server, allowing them to modify app data or behavior, and ultimately take full control of the server.

## Reading arbitary files via path traversal
Imagine a shopping application that displays images of items for sale. This might load an image using the following HTML:
```html
<img src="/loadImage?filename=218.png">
```

The loadImage URL takes a filename parameter and returns the contents of the specified file. The image files are stored on disk in the location /var/www/images/. To return an image, the application appends the requested filename to this base directory and uses a filesystem API to read the contents of the file. In other words, the application reads from the following file path:
```html
/var/www/images/218.png
```

This application implements no defenses against path traversal attacks. As a result, an attacker can request the following URL to retrieve the /etc/passwd file from the server's filesystem:
```html
https://insecure-website.com/loadImage?filename=../../../etc/passwd
```

This causes the application to read from the following file path:
```html
/var/www/images/../../../etc/passwd
```

The sequence ../ is valid within a file path, and means to step up one level in the directory structure. The three consecutive ../ sequences step up from /var/www/images/ to the filesystem root, and so the file that is actually read is:
```html
/etc/passwd
```

On Unix-based operating systems, this is a standard file containing details of the users that are registered on the server, but an attacker could retrieve other arbitrary files using the same technique.

On Windows, both ../ and ..\ are valid directory traversal sequences. The following is an example of an equivalent attack against a Windows-based server:
```html
https://insecure-website.com/loadImage?filename=..\..\..\windows\win.ini
```

## Potential Impact of Path Traversal (Post-Exploitation)

Once an attacker successfully retrieves /etc/passwd via Path Traversal, the vulnerability transitions from a simple Information Disclosure to a potential full system compromise.

Here are the primary attack vectors following this leak:
1. User Enumeration & SSH Hijacking

    Discovery: The /etc/passwd file reveals valid system users (e.g., peter, carlos, elmer) and their home directories.

    Exploitation: An attacker will attempt to read sensitive files within these directories, specifically SSH private keys at ~/.ssh/id_rsa. If successful, the attacker can gain direct terminal access (Shell) via SSH without needing a password.

2. Credential Harvesting (Secrets Disclosure)

    Discovery: Knowing the web root (usually /var/www/html), an attacker can target application-specific configuration files.

    Exploitation: Targeting files like .env, config.php, or settings.py often reveals database credentials, API keys, and hardcoded secrets, allowing the attacker to pivot into the internal database or cloud infrastructure.

3. Remote Code Execution (RCE) via Log Poisoning

    Exploitation: If the attacker can access system logs (e.g., /var/log/apache2/access.log), they can perform "Log Poisoning." By sending a crafted request containing a PHP or Python payload, the malicious code is written into the logs. The attacker then uses the Path Traversal vulnerability to "include" the log file, forcing the server to execute the injected code.

4. Service Identification

    Discovery: The presence of users like mysql, postgres, or mongodb confirms the underlying database technology.

    Exploitation: This allows for targeted attacks against those specific services if they are exposed locally or misconfigured.

🛡️ Developer Prevention (Remediation)

As a Senior Developer, I recognize that the root cause is untrusted user input being used directly in file system APIs.

    Avoid Dynamic Paths: Never pass raw user input to fs.readFile() or similar.

    Sanitization: Use path.basename() in Node.js to strip directory navigation sequences.

    Validation: Implement an "Allow-list" of permitted filenames.

    Infrastructure: Ensure the application runs with a Least Privilege user (e.g., www-data) that has no read access to sensitive system files like /etc/shadow or other users' home directories.