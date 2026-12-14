class RelancesController < ApplicationController
  def create
    @ecole = Ecole.find(params[:ecole_id])          
    @relance = @ecole.relances.new(relance_params)  
    @relance.membre = current_membre                
    @relance.etat = "à relancer"
    @relance.save
    redirect_to @ecole
  end
   def update
    @ecole = Ecole.find(params[:ecole_id])
    @relance = @ecole.relances.find(params[:id])     
    @relance.update(etat: "faite", date_faite: Date.today)
    redirect_to @ecole
  end
   private
  def relance_params
    params.expect(relance: [:date_prevue, :raison])
  end
end
