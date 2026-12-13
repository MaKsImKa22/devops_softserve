// One-time Jenkins setup without the web wizard: install plugins and mark setup as done.
// The "admin" user created by Jenkins on first start stays; its password is initialAdminPassword.
import jenkins.model.Jenkins
import jenkins.install.InstallState

def j = Jenkins.get()
def uc = j.updateCenter
def plugins = ['workflow-aggregator', 'git', 'github', 'junit', 'timestamper',
               'credentials-binding', 'plain-credentials', 'pipeline-stage-view', 'ws-cleanup']

uc.updateAllSites()
def jobs = plugins.findAll { !j.pluginManager.getPlugin(it) }.collect { name ->
    def p = uc.getPlugin(name)
    println "installing ${name}"
    p.deploy(true)
}
jobs.each { it.get() }

j.setInstallState(InstallState.INITIAL_SETUP_COMPLETED)
j.save()
println "plugins done, restart needed: ${uc.isRestartRequiredForCompletion()}"
