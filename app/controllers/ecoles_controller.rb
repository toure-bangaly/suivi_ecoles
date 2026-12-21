class EcolesController < ApplicationController
  def index
    @ecoles = ecoles_autorisees
  end

  def show
    @ecole = ecoles_autorisees.find(params[:id])
  end

  def new
    @ecole = Ecole.new
  end

  def create
    @ecole = Ecole.new(ecole_params)
    @ecole.membre = current_membre unless current_membre.admin?
    if @ecole.save
      redirect_to @ecole
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @ecole = ecoles_autorisees.find(params[:id])
  end

  def update
    @ecole = ecoles_autorisees.find(params[:id])
    if @ecole.update(ecole_params)
      redirect_to @ecole
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def a_relancer
    @ecoles = ecoles_autorisees.select(&:a_relancer?)
  end

  def resumer
    @ecole = ecoles_autorisees.find(params[:id])
    texte = @ecole.echanges.order(date: :desc).map { |e| "#{e.date} - #{e.type_echan} (#{e.resultat}) : #{e.note}" }.join("\n")
    if texte.blank?
      redirect_to @ecole, alert: "Aucun échange à résumer."
      return
    end
    flash[:resume] = ::OpenrouterClient.new.chat("Résume ces échanges en 5 lignes maximum, en français, en donnant la situation et la prochaine action conseillée :\n#{texte}")
    redirect_to @ecole
  end

  def suggerer_relance
    @ecole = ecoles_autorisees.find(params[:id])
    texte = @ecole.echanges.order(date: :desc).map { |e| "#{e.date} - #{e.type_echan} (#{e.resultat}) : #{e.note}" }.join("\n")
    flash[:suggestion_relance] = ::OpenrouterClient.new.chat("Tu es un assistant commercial. École: #{@ecole.nom}, étape: #{@ecole.etape}. Historique:\n#{texte}\nPropose la prochaine relance en 3 lignes: quand, par quel canal, et quel message.")
    redirect_to @ecole
  end

  def preparer_appel
    @ecole = ecoles_autorisees.find(params[:id])
    texte = @ecole.echanges.order(date: :desc).map { |e| "#{e.date} - #{e.type_echan} (#{e.resultat}) : #{e.note}" }.join("\n")
    contacts = @ecole.contacts.map { |c| "#{c.prenom} #{c.nom} (#{c.fonction}) #{c.tel}" }.join(", ")
    flash[:preparation_appel] = ::OpenrouterClient.new.chat("Prépare un appel téléphonique. École: #{@ecole.nom} (#{@ecole.ville}), étape: #{@ecole.etape}. Contacts: #{contacts}. Historique:\n#{texte}\nDonne: objectif de l'appel, 3 points à dire, 2 questions à poser, objection probable + réponse. Bref.")
    redirect_to @ecole
  end

  def rapport_pedagogique
    @ecoles = ecoles_autorisees
    resume = @ecoles.map { |e| "#{e.nom} (#{e.ville}) étape=#{e.etape} statut=#{e.statut} échanges=#{e.echanges.size} relances=#{e.relances.where(etat: 'à relancer').count} à_relancer=#{e.a_relancer?}" }.join("\n")
    flash[:rapport] = ::OpenrouterClient.new.chat("Fais un rapport pédagogique global court en français à partir de ces écoles. Donne: synthèse, points d'attention, 3 actions prioritaires.\n#{resume}")
    redirect_to ecoles_path
  end
  
  def transcrire
    @ecole = ecoles_autorisees.find(params[:id])
    audio = params[:audio].read
    format = params[:format].to_s.sub("audio/", "").split(";").first
    format = "ogg" unless %w[ogg webm wav mp3 flac m4a aac].include?(format)
    texte = ::OpenrouterClient.new.transcrire(audio, format)
    render json: { text: texte }
  end

  private

  def ecole_params
    attrs = [:nom, :ville, :etape, :motif_perte, :statut, :type_ecole, :cycle, :drena, :nombre_classes, :nombre_enseignants]
    attrs << :membre_id if current_membre.admin?
    params.expect(ecole: attrs)
  end

  def ecoles_autorisees
    if current_membre.admin?
      Ecole.all
    else
      current_membre.ecoles
    end
  end
end
