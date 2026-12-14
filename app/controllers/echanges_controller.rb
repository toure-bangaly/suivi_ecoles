class EchangesController < ApplicationController
  def create
    @ecole = Ecole.find(params[:ecole_id])
    @echange = @ecole.echanges.new(echange_params)
    @echange.membre = current_membre
    if @echange.save
      redirect_to @ecole, notice: 'Échange ajouté avec succès.'
    else
      redirect_to @ecole, alert: 'Erreur lors de l\'ajout de l\'échange.'
    end
  end

  private

  def echange_params
    params.expect(echange: [:type_echan, :date, :nom_interlocuteur, :note, :resultat, :prochaine_etape])
  end
end