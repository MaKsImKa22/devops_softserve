// One-time Jenkins setup: credential with .env + pipeline job "teachua".
// Copy to /var/lib/jenkins/init.groovy.d/ and restart Jenkins; it removes nothing and skips what already exists.
import jenkins.model.Jenkins
import com.cloudbees.plugins.credentials.CredentialsScope
import com.cloudbees.plugins.credentials.SystemCredentialsProvider
import com.cloudbees.plugins.credentials.domains.Domain
import org.jenkinsci.plugins.plaincredentials.impl.FileCredentialsImpl
import com.cloudbees.plugins.credentials.SecretBytes
import org.jenkinsci.plugins.workflow.job.WorkflowJob
import org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition
import hudson.plugins.git.GitSCM
import hudson.plugins.git.BranchSpec
import hudson.triggers.SCMTrigger
import com.cloudbees.jenkins.GitHubPushTrigger

def j = Jenkins.get()
def envFile = new File('/var/lib/jenkins/teachua.env')

def store = SystemCredentialsProvider.getInstance()
if (envFile.exists() && !store.getCredentials().any { it.id == 'teachua-env' }) {
    store.getCredentials().add(new FileCredentialsImpl(CredentialsScope.GLOBAL, 'teachua-env',
        'TeachUA .env', '.env', SecretBytes.fromBytes(envFile.bytes)))
    store.save()
    println 'teachua-env credential created'
}

if (j.getItem('teachua') == null) {
    def job = j.createProject(WorkflowJob, 'teachua')
    def scm = new GitSCM(GitSCM.createRepoList('https://github.com/MaKsImKa22/devops_softserve.git', null),
        [new BranchSpec('*/main')], null, null, [])
    job.setDefinition(new CpsScmFlowDefinition(scm, 'Jenkinsfile'))
    job.addTrigger(new GitHubPushTrigger())
    job.addTrigger(new SCMTrigger('H/5 * * * *'))
    job.save()
    println 'teachua job created'
}
