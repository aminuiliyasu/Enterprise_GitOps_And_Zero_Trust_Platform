# Contributing to Enterprise GitOps & Zero-Trust Platform

Thank you for your interest in contributing! This is a learning project, and contributions are welcome.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:
1. Check if the issue already exists
2. Create a new issue with a clear description
3. Include steps to reproduce (if it's a bug)
4. Add relevant labels

### Suggesting Enhancements

Have an idea for improvement?
1. Open an issue describing your idea
2. Explain the use case and benefits
3. Discuss implementation approach
4. Wait for feedback before implementing

### Submitting Pull Requests

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow the existing code style
   - Add comments for complex logic
   - Update documentation if needed

4. **Test your changes**
   ```bash
   # Test Terraform
   cd terraform && terraform validate && terraform fmt
   
   # Test Kubernetes manifests
   kubectl apply --dry-run=client -f kubernetes/
   ```

5. **Commit your changes**
   ```bash
   git commit -m "Add: description of your changes"
   ```

6. **Push and create a PR**
   - Push to your fork
   - Create a pull request
   - Describe your changes clearly

## Code Style

### Terraform
- Use consistent indentation (2 spaces)
- Run `terraform fmt` before committing
- Use meaningful variable names
- Add comments for complex configurations

### Kubernetes Manifests
- Follow Kubernetes best practices
- Use consistent labels
- Add resource limits
- Include health checks (readiness/liveness probes)

### Shell Scripts
- Use `#!/bin/bash` shebang
- Add error handling (`set -e`)
- Add comments explaining complex operations
- Make scripts executable

## Documentation

When adding new features:
- Update README.md if needed
- Add examples in docs/
- Update learning-guide.md if it's a new concept
- Add inline comments in code

## Testing

Before submitting:
- Terraform validates successfully
- Kubernetes manifests are valid
- No hardcoded secrets
- Security scans pass
- Documentation is updated

## Areas for Contribution

### High Priority
- Additional sample applications
- Monitoring and observability setup
- Network policies implementation
- RBAC policies
- Backup and restore procedures

### Medium Priority
- Multi-environment setup (dev/staging/prod)
- Cost monitoring dashboards
- Disaster recovery procedures
- Performance optimization guides
- Security hardening guides

### Nice to Have
- Video tutorials
- Interactive demos
- More example applications
- Integration tests
- E2E testing setup

## Questions?

Feel free to:
- Open an issue for discussion
- Ask questions in discussions
- Reach out for clarification

Thank you for contributing!
