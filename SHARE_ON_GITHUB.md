# Share Foto Beauty AI on GitHub

This project folder is already connected to:

<https://github.com/prakashs2197/Foto-Beauty>

The current branch is `main`. The project files in the working folder still need to be reviewed, committed, and pushed before friends can see the latest version.

## Before you publish

Choose who should be able to see the source code:

- **Public repository:** anyone can view and clone the project. Use this only if you are comfortable making all committed files public.
- **Private repository:** only you and people you invite can access it. On GitHub, open the repository's **Settings → Collaborators** (the wording may be **Collaborators and teams**) and invite each friend's GitHub account.

Do not upload passwords, API keys, private photos, or other personal files. The `.gitignore` file excludes `/tools/realesrgan/`, so the downloaded executable and model weights are not added to GitHub. Friends download the model package on their own computer using `setup-local-ai.ps1`.

This shares the source code, not a hosted AI website. GitHub Pages cannot run the PowerShell AI service. Each friend needs to clone the project and run the local setup and server on their own compatible Windows computer. The service listens only on `127.0.0.1`, so your running server is not shared with friends.

## Step 1: Choose repository visibility

1. Sign in to GitHub in your browser and open <https://github.com/prakashs2197/Foto-Beauty>.
2. Check whether the repository is **Public** or **Private**.
3. If you want all friends to access the code without invitations, change it to **Public** in **Settings → General → Danger Zone → Change repository visibility**.
4. If you want it to stay **Private**, leave it private and invite friends through **Settings → Collaborators**.

Changing a repository to public also makes its committed history publicly visible. Review the project before changing this setting.

## Step 2: Review the files in PowerShell

Open PowerShell in VS Code (**Terminal → New Terminal** or **Ctrl+`**) and run:

```powershell
Set-Location -LiteralPath "D:\foto beauty ai\Foto Beauty"
git remote -v
git branch --show-current
git status --short
```

Confirm that the remote is `https://github.com/prakashs2197/Foto-Beauty.git` and the branch is `main`.

Confirm that the downloaded model executable is ignored:

```powershell
git check-ignore -v .\tools\realesrgan\realesrgan-ncnn-vulkan.exe
```

It should show the `/tools/realesrgan/` rule from `.gitignore`. If this command says the file is not ignored, stop and ask for help before staging anything.

## Step 3: Stage only the project source and documentation

Use this explicit file list so model binaries and personal files are not included:

```powershell
git add .gitignore README.md RESTART_LOCAL_AI.md SHARE_ON_GITHUB.md index.html setup-local-ai.ps1 start-local-ai.ps1
```

Review exactly what will be committed:

```powershell
git status --short
git diff --cached --stat
git diff --cached --check
```

The staged files should be the source, scripts, and documentation listed above. Do not continue if you see photos, credentials, `.env` files, or anything else you do not intend to share. The ignored `tools\realesrgan\` folder should not appear as a staged file.

## Step 4: Commit the files

If the staged list looks right, create a commit:

```powershell
git commit -m "Share Foto Beauty AI project"
```

If Git asks you to set your name or email, use the identity you want associated with your GitHub commits. Do not put passwords or access tokens into the commit message or source files.

## Step 5: Push the commit to GitHub

Run:

```powershell
git push -u origin main
```

Git may open a browser sign-in or ask Git Credential Manager to authenticate. Sign in to the GitHub account that owns or has write access to this repository. Never paste an access token into a public chat or commit it to the project.

When the push finishes, refresh <https://github.com/prakashs2197/Foto-Beauty> and confirm that the latest commit and files are visible.

If Git says the push was rejected because GitHub has commits you do not have locally, do **not** use `--force`. Stop and ask for help reconciling the two histories safely.

## Step 6: Send friends the repository link

Send them:

<https://github.com/prakashs2197/Foto-Beauty>

For a private repository, invite their GitHub account first and wait for them to accept. Friends should use the setup steps in `README.md` and `RESTART_LOCAL_AI.md`; each person downloads the model package and runs the service locally.

## Optional: GitHub Desktop

If you prefer buttons instead of Git commands:

1. Install and sign in to GitHub Desktop.
2. Choose **File → Add Local Repository** and select `D:\foto beauty ai\Foto Beauty`.
3. In the **Changes** tab, review the file list. Confirm `tools\realesrgan\` and any private files are not included.
4. Enter a summary such as `Share Foto Beauty AI project`, then choose **Commit to main**.
5. Choose **Push origin** and complete any GitHub browser sign-in.
6. Refresh the repository page and send its link to your friends.

If GitHub Desktop offers to publish a new repository instead, stop and verify that it is using the existing `Foto-Beauty` repository and the intended public/private setting.
